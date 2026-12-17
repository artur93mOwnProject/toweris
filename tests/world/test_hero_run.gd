extends TestCase
## Bieg bohatera (Shift) i rozmowa przez ladę (zasięg rozmowy postaci).


func test_running_is_default_and_shift_walks() -> void:
	assert_eq(Hero.step_duration(false, 0.27, 0.15), 0.15, "domyślnie bieg")
	assert_eq(Hero.step_duration(true, 0.27, 0.15), 0.27, "Shift = chód")


func test_default_run_is_clearly_faster() -> void:
	var hero := Hero.new()
	assert_true(hero.run_step_time < hero.step_time * 0.8, "bieg wyraźnie szybszy od chodu")
	hero.free()


func test_run_animations_exist_in_all_directions() -> void:
	var frames: SpriteFrames = load("res://data/sprites/hero_frames.tres")
	for dir_name: String in Hero.DIRECTION_NAMES.values():
		assert_eq(frames.get_frame_count(Hero.RUN + dir_name), frames.get_frame_count(Hero.WALK + dir_name), "bieg %s ma tyle klatek co chód" % dir_name)


func test_character_is_addressed_over_counter_cells() -> void:
	var shopkeeper := Interactable.new()
	shopkeeper.cell = Vector2i(7, 3)
	shopkeeper.reach_cells = [Vector2i(0, 2), Vector2i(1, 2)] as Array[Vector2i]
	assert_true(shopkeeper.addressed_at(Vector2i(7, 3)), "sama postać")
	assert_true(shopkeeper.addressed_at(Vector2i(8, 5)), "nad ladą")
	assert_false(shopkeeper.addressed_at(Vector2i(7, 4)), "kratka lady bez zasięgu")
	shopkeeper.free()
