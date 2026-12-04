extends TestCase
## Test ramy ścian pokoju (RoomBuilder.frame_tile): rogi, krawędzie i wnętrze.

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
