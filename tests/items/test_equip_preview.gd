extends TestCase
## Testy podglądu zmiany ekwipunku (EquipPreview): wartości przed i po, kierunek zmiany, obrażenia.

var hero: Battler
var inventory: Inventory


func before_each() -> void:
	var stats := BattlerStats.new()
	stats.attack = 3
	stats.damage_min = 1
	stats.damage_max = 3
	stats.defense = 2
	hero = Battler.new(stats)
	inventory = Inventory.new()


func _item(slot: Item.Slot, attack: int, defense: int) -> Item:
	var item := Item.new()
	item.slot = slot
	item.attack_bonus = attack
	item.defense_bonus = defense
	return item


func _row(rows: Array[EquipPreview.Row], key: String) -> EquipPreview.Row:
	for row in rows:
		if row.key == key:
			return row
	return null


func test_rows_follow_hero_sheet_order_and_end_with_damage() -> void:
	var keys: Array[String] = []
	for row in EquipPreview.rows(hero, Item.Slot.WEAPON, null):
		keys.append(row.key)
	var expected: Array[String] = ["STAT_ATTACK", "STAT_DEFENSE", "STAT_MAGIC_DEFENSE", "STAT_POWER",
		"STAT_SPEED", "STAT_LUCK", "STAT_DAMAGE"]
	assert_eq(keys, expected)


func test_new_weapon_raises_attack_and_damage() -> void:
	var rows := EquipPreview.rows(hero, Item.Slot.WEAPON, _item(Item.Slot.WEAPON, 2, 0))
	var attack := _row(rows, "STAT_ATTACK")
	assert_eq([attack.before, attack.after, attack.change], ["3", "5", 1])
	var damage := _row(rows, "STAT_DAMAGE")
	assert_eq([damage.before, damage.after, damage.change], ["4-6", "6-8", 1])
	assert_eq(_row(rows, "STAT_DEFENSE").change, 0)


func test_swap_compares_with_worn_item_in_same_slot() -> void:
	var old_helmet := _item(Item.Slot.HELMET, 0, 3)
	inventory.add(old_helmet)
	hero.equipment.equip(old_helmet, inventory)
	var defense := _row(EquipPreview.rows(hero, Item.Slot.HELMET, _item(Item.Slot.HELMET, 0, 1)), "STAT_DEFENSE")
	assert_eq([defense.before, defense.after, defense.change], ["5", "3", -1])


func test_remove_preview_drops_worn_bonus() -> void:
	var axe := _item(Item.Slot.WEAPON, 2, 0)
	inventory.add(axe)
	hero.equipment.equip(axe, inventory)
	var attack := _row(EquipPreview.rows(hero, Item.Slot.WEAPON, null), "STAT_ATTACK")
	assert_eq([attack.before, attack.after, attack.change], ["5", "3", -1])


func test_other_slots_do_not_change_preview() -> void:
	var axe := _item(Item.Slot.WEAPON, 2, 0)
	inventory.add(axe)
	hero.equipment.equip(axe, inventory)
	var attack := _row(EquipPreview.rows(hero, Item.Slot.BOOTS, null), "STAT_ATTACK")
	assert_eq([attack.before, attack.after, attack.change], ["5", "5", 0], "pusty but nie zdejmuje broni")
