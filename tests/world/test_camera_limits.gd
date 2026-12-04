extends TestCase
## Test granic kamery (CameraLimits): duża mapa bez zmian, mała mapa wyśrodkowana na ekranie.

const VIEW := Vector2i(480, 270)


func test_large_map_keeps_its_bounds() -> void:
	var map := Rect2i(0, 0, 576, 384)
	assert_eq(CameraLimits.fit(map, VIEW), map)


func test_small_map_is_centered() -> void:
	var limits := CameraLimits.fit(Rect2i(0, 0, 208, 160), VIEW)
	assert_eq(limits.size, VIEW)
	assert_eq(limits.position, Vector2i(-136, -55))


func test_narrow_map_grows_only_where_too_small() -> void:
	var limits := CameraLimits.fit(Rect2i(32, 0, 200, 400), VIEW)
	assert_eq(limits, Rect2i(-108, 0, 480, 400))
