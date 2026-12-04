extends TestCase
## Test ścian pokoju (RoomBuilder): rama (rogi, krawędzie, wnętrze) i kratki ścian działowych.

const ROOM := Rect2i(0, 0, 5, 4)
const INSIDE := Vector2i(-1, -1)


func test_corners_use_frame_corners() -> void:
	assert_eq(RoomBuilder.frame_tile(ROOM, Vector2i(0, 0)), Vector2i(0, 0))
	assert_eq(RoomBuilder.frame_tile(ROOM, Vector2i(4, 0)), Vector2i(4, 0))
	assert_eq(RoomBuilder.frame_tile(ROOM, Vector2i(0, 3)), Vector2i(0, 4))
	assert_eq(RoomBuilder.frame_tile(ROOM, Vector2i(4, 3)), Vector2i(4, 4))


func test_edges_use_tile_next_to_corner() -> void:
	assert_eq(RoomBuilder.frame_tile(ROOM, Vector2i(2, 0)), Vector2i(1, 0))
	assert_eq(RoomBuilder.frame_tile(ROOM, Vector2i(0, 2)), Vector2i(0, 1))
	assert_eq(RoomBuilder.frame_tile(ROOM, Vector2i(4, 1)), Vector2i(4, 1))
	assert_eq(RoomBuilder.frame_tile(ROOM, Vector2i(2, 3)), Vector2i(1, 4))


func test_inside_has_no_wall() -> void:
	assert_eq(RoomBuilder.frame_tile(ROOM, Vector2i(2, 2)), INSIDE)


func test_line_cells_horizontal_includes_both_ends() -> void:
	var expected: Array[Vector2i] = [Vector2i(2, 5), Vector2i(3, 5), Vector2i(4, 5)]
	assert_eq(RoomBuilder.line_cells(Vector2i(2, 5), Vector2i(4, 5)), expected)


func test_line_cells_vertical_in_reverse_order() -> void:
	var expected: Array[Vector2i] = [Vector2i(1, 3), Vector2i(1, 2), Vector2i(1, 1)]
	assert_eq(RoomBuilder.line_cells(Vector2i(1, 3), Vector2i(1, 1)), expected)


func test_line_cells_single_cell() -> void:
	var expected: Array[Vector2i] = [Vector2i(4, 4)]
	assert_eq(RoomBuilder.line_cells(Vector2i(4, 4), Vector2i(4, 4)), expected)
