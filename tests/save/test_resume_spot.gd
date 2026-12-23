extends TestCase

const SAVED := Vector2i(5, 5)


func _find(free: Array[Vector2i], taken: Array[Vector2i]) -> Vector2i:
	return ResumeSpot.find(SAVED, free.has, taken.has)


func test_hero_returns_exactly_where_saved() -> void:
	assert_eq(_find([SAVED], []), SAVED)


func test_monster_on_the_cell_moves_hero_next_to_it() -> void:
	assert_eq(_find([SAVED, Vector2i(6, 5)], [SAVED]), Vector2i(6, 5))


func test_hero_never_jumps_over_a_wall() -> void:
	assert_eq(_find([SAVED, Vector2i(7, 5)], [SAVED]), ResumeSpot.NONE)


func test_blocked_cell_means_the_scene_start() -> void:
	assert_eq(_find([Vector2i(6, 5)], []), ResumeSpot.NONE)
