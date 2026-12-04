extends TestCase
## Testy kursora menu (MenuCursor): ruch, zawijanie, pusta lista.

var cursor: MenuCursor


func before_each() -> void:
	cursor = MenuCursor.new()
	cursor.count = 3


func test_moves_down_and_up() -> void:
	cursor.move(1)
	assert_eq(cursor.index, 1)
	cursor.move(-1)
	assert_eq(cursor.index, 0)


func test_wraps_from_last_to_first() -> void:
	cursor.move(3)
	assert_eq(cursor.index, 0)
	cursor.move(-1)
	assert_eq(cursor.index, 2)


func test_shrinking_list_keeps_cursor_inside() -> void:
	cursor.index = 2
	cursor.count = 1
	assert_eq(cursor.index, 0)


func test_empty_list_does_not_move() -> void:
	cursor.count = 0
	cursor.move(1)
	assert_eq(cursor.index, 0)
