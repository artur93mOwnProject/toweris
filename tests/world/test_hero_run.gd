extends TestCase
## Bieg bohatera (Shift) i rozmowa przez ladę (zasięg rozmowy postaci).


func test_running_step_is_faster_than_walking() -> void:
	assert_eq(Hero.step_duration(false, 0.27, 0.15), 0.27, "chód")
	assert_eq(Hero.step_duration(true, 0.27, 0.15), 0.15, "bieg")


func test_default_run_is_clearly_faster() -> void:
	var hero := Hero.new()
	assert_true(hero.run_step_time < hero.step_time * 0.7, "bieg wyraźnie szybszy od chodu")
	hero.free()


func test_character_is_addressed_over_counter_cells() -> void:
	var shopkeeper := Interactable.new()
	shopkeeper.cell = Vector2i(7, 3)
	shopkeeper.reach_cells = [Vector2i(0, 2), Vector2i(1, 2)] as Array[Vector2i]
	assert_true(shopkeeper.addressed_at(Vector2i(7, 3)), "sama postać")
	assert_true(shopkeeper.addressed_at(Vector2i(8, 5)), "nad ladą")
	assert_false(shopkeeper.addressed_at(Vector2i(7, 4)), "kratka lady bez zasięgu")
	shopkeeper.free()
