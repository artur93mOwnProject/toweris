extends TestCase
## Testy siatki mapy i obiektów blokujących ruch.


func test_cell_and_position_round_trip() -> void:
	assert_eq(Grid.to_cell(Vector2(344, 88)), Vector2i(21, 5))
	assert_eq(Grid.to_position(Vector2i(21, 5)), Vector2(344, 88))
	assert_eq(Grid.to_cell(Grid.to_position(Vector2i(-3, 7))), Vector2i(-3, 7))


func test_centered_footprint_grows_up_from_origin() -> void:
	assert_eq(Grid.centered_footprint(Vector2i(3, 2)), Rect2i(-1, -1, 3, 2))
	assert_eq(Grid.centered_footprint(Vector2i.ONE), Rect2i(0, 0, 1, 1))


func test_covers_uses_relative_footprint() -> void:
	var fp := Rect2i(-1, -4, 4, 5)  # dom: drzwi w drugiej kolumnie dolnego rzędu
	assert_true(Grid.covers(Vector2i(17, 12), fp, Vector2i(16, 12)))
	assert_true(Grid.covers(Vector2i(17, 12), fp, Vector2i(19, 8)))
	assert_false(Grid.covers(Vector2i(17, 12), fp, Vector2i(20, 12)), "na prawo od domu")
	assert_false(Grid.covers(Vector2i(17, 12), fp, Vector2i(17, 13)), "przed drzwiami")
	assert_false(Grid.covers(Vector2i(17, 12), fp, Vector2i(17, 7)), "za dachem")


func test_map_object_lists_covered_cells() -> void:
	var obj := MapObject.new()
	obj.footprint = Rect2i(0, 0, 2, 1)
	obj.cell = Vector2i(5, 5)
	assert_eq(obj.covered_cells(), [Vector2i(5, 5), Vector2i(6, 5)] as Array[Vector2i])
	assert_true(obj.blocks(Vector2i(6, 5)))
	assert_false(obj.blocks(Vector2i(7, 5)))
	obj.free()
