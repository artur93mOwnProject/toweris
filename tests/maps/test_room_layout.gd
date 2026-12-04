extends TestCase
## Testy układu pokoju z PixelLab na siatce 16 px (podłoga, kratka i footprint mebla, przesunięcie grafiki).


func test_floor_takes_only_whole_cells() -> void:
	var cells := RoomLayout.cells_inside(Rect2i(16, 48, 32, 16))  # dokładnie 2 kratki
	assert_eq(cells, [Vector2i(1, 3), Vector2i(2, 3)] as Array[Vector2i])
	assert_eq(RoomLayout.cells_inside(Rect2i(20, 48, 40, 16)), [Vector2i(2, 3)] as Array[Vector2i],
		"kratki przecięte brzegiem nie są podłogą")


func test_pixellab_room_floor_is_14_by_12() -> void:
	assert_eq(RoomLayout.cells_inside(Rect2i(16, 48, 224, 192)).size(), 14 * 12)


func test_piece_stands_on_bottom_left_cell() -> void:
	var bed := Rect2i(1, 3, 4, 5)  # kratki x 1–4, y 3–7
	assert_eq(RoomLayout.piece_cell(bed), Vector2i(1, 7))
	assert_eq(RoomLayout.piece_footprint(bed), Rect2i(0, -4, 4, 5))


func test_footprint_covers_same_cells_as_given() -> void:
	var table := Rect2i(7, 8, 3, 2)
	var cell := RoomLayout.piece_cell(table)
	for y in range(table.position.y, table.end.y):
		for x in range(table.position.x, table.end.x):
			assert_true(Grid.covers(cell, RoomLayout.piece_footprint(table), Vector2i(x, y)), "%d,%d" % [x, y])
	assert_false(Grid.covers(cell, RoomLayout.piece_footprint(table), Vector2i(7, 10)))


func test_sprite_offset_puts_piece_where_it_was_painted() -> void:
	var cell := Vector2i(1, 7)
	var offset := RoomLayout.sprite_offset(Vector2i(18, 41), cell)
	assert_eq(Grid.to_position(cell) + offset, Vector2(18, 41))


func test_cells_except_keeps_entry_free() -> void:
	var cells := RoomLayout.cells_except(Rect2i(12, 3, 3, 2), Rect2i(12, 3, 1, 1))
	assert_eq(cells.size(), 5)
	assert_false(cells.has(Vector2i(12, 3)), "stopień, na który się wchodzi, zostaje wolny")
	assert_true(cells.has(Vector2i(14, 4)))
