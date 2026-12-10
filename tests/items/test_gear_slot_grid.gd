extends TestCase
## Testy kursora po ramkach ekwipunku (GearSlotGrid): skoki strzałkami po konturze postaci.


func _moved(from: Item.Slot, direction: Vector2i) -> Item.Slot:
	var grid := GearSlotGrid.new()
	grid.current = from
	grid.move(direction)
	return grid.current


func test_every_slot_has_a_cell() -> void:
	for slot in Equipment.SLOTS:
		assert_true(GearSlotGrid.CELLS.has(slot), "brak komórki dla miejsca %d" % slot)
	assert_eq(GearSlotGrid.CELLS.size(), Equipment.SLOTS.size())


func test_starts_on_weapon() -> void:
	assert_eq(GearSlotGrid.new().current, Item.Slot.WEAPON)


func test_straight_moves() -> void:
	assert_eq(_moved(Item.Slot.WEAPON, Vector2i.RIGHT), Item.Slot.SHIELD, "z dłoni do dłoni")
	assert_eq(_moved(Item.Slot.SHIELD, Vector2i.LEFT), Item.Slot.WEAPON)
	assert_eq(_moved(Item.Slot.ARMOR, Vector2i.UP), Item.Slot.HELMET)
	assert_eq(_moved(Item.Slot.BADGE, Vector2i.DOWN), Item.Slot.SHIELD)
	assert_eq(_moved(Item.Slot.ARMOR, Vector2i.DOWN), Item.Slot.BOOTS)
	assert_eq(_moved(Item.Slot.WEAPON, Vector2i.UP), Item.Slot.ARMOR)
	assert_eq(_moved(Item.Slot.HELMET, Vector2i.DOWN), Item.Slot.ARMOR, "prosto w dół, nie na przypinkę")
	assert_eq(_moved(Item.Slot.HELMET, Vector2i.RIGHT), Item.Slot.BADGE)


func test_prefers_straight_line_over_diagonal() -> void:
	assert_eq(_moved(Item.Slot.BOOTS, Vector2i.UP), Item.Slot.ARMOR, "nie dłoń po skosie")


func test_falls_back_to_diagonal_when_nothing_straight() -> void:
	assert_eq(_moved(Item.Slot.SHIELD, Vector2i.DOWN), Item.Slot.BOOTS)
	assert_eq(_moved(Item.Slot.ARMOR, Vector2i.LEFT), Item.Slot.WEAPON)


func test_edge_does_not_move() -> void:
	var grid := GearSlotGrid.new()
	grid.current = Item.Slot.HELMET
	assert_false(grid.move(Vector2i.UP))
	assert_eq(grid.current, Item.Slot.HELMET)
