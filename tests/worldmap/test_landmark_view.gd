extends TestCase
## Uniesienie kamery przy Hanatace: daleko brak, blisko pełne, po drodze płynnie i o całe piksele.


func test_lift_grows_when_hero_comes_closer() -> void:
	assert_eq(LandmarkView.lift_at(LandmarkView.FAR), 0.0)
	assert_eq(LandmarkView.lift_at(LandmarkView.NEAR), LandmarkView.LIFT)
	var last := 0.0
	for i in 13:
		var lift := LandmarkView.lift_at(LandmarkView.FAR - i)
		assert_true(lift >= last and lift == roundf(lift))
		last = lift


func test_hero_stays_on_screen() -> void:
	var half_screen: int = ProjectSettings.get_setting("display/window/size/viewport_height") / 2
	assert_true(LandmarkView.LIFT < half_screen - Grid.TILE_SIZE * 2)
