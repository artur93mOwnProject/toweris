extends TestCase
## Przeliczenia pomniejszonej mapy.


func test_fit_keeps_proportions() -> void:
	assert_eq(MapLayout.fit(Vector2(576, 384), Vector2(288, 192)), Vector2(288, 192))
	assert_eq(MapLayout.fit(Vector2(640, 416), Vector2(96, 64)), Vector2(96, 62))


func test_fit_never_enlarges() -> void:
	assert_eq(MapLayout.fit(Vector2(160, 128), Vector2(288, 192)), Vector2(160, 128))


func test_point_stays_inside_picture() -> void:
	var world := Vector2(320, 320)
	assert_eq(MapLayout.point(Rect2i(0, 0, 1, 1), world, Vector2(80, 80), 5), Vector2(5, 5))
	assert_eq(MapLayout.point(Rect2i(19, 19, 2, 2), world, Vector2(80, 80), 5), Vector2(75, 75))


func test_exit_arrow_points_outwards() -> void:
	var size := Vector2i(20, 10)
	assert_eq(MapLayout.exit_direction(Rect2i(5, 0, 4, 1), size), Vector2i.UP)
	assert_eq(MapLayout.exit_direction(Rect2i(19, 3, 1, 4), size), Vector2i.RIGHT)
	assert_eq(MapLayout.exit_direction(Rect2i(0, 3, 1, 4), size), Vector2i.LEFT)
	assert_eq(MapLayout.exit_direction(Rect2i(5, 9, 2, 1), size), Vector2i.DOWN)
	assert_eq(MapLayout.exit_direction(Rect2i(5, 5, 1, 1), size), Vector2i.UP)
