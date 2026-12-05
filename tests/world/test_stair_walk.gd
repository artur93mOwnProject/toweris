extends TestCase
## Testy przejścia po schodach: kratki trasy, start trasy przybycia, zanikanie bohatera.

const DOWN_INTO_STAIRWELL: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.DOWN]


func test_cells_follow_steps_from_start() -> void:
	assert_eq(StairWalk.cells(Vector2i(12, 3), DOWN_INTO_STAIRWELL),
		[Vector2i(13, 3), Vector2i(13, 4), Vector2i(13, 5)] as Array[Vector2i])


func test_arrival_starts_so_that_walk_ends_on_spawn() -> void:
	var dirs: Array[Vector2i] = [Vector2i.DOWN, Vector2i.DOWN, Vector2i.DOWN]
	var start := StairWalk.start_for(Vector2i(13, 8), dirs)
	assert_eq(start, Vector2i(13, 5))
	assert_eq(StairWalk.cells(start, dirs).back(), Vector2i(13, 8))


func test_only_single_steps_are_valid() -> void:
	assert_true(StairWalk.is_valid(DOWN_INTO_STAIRWELL))
	assert_false(StairWalk.is_valid([Vector2i(1, 1)] as Array[Vector2i]), "bez skosów")
	assert_false(StairWalk.is_valid([Vector2i(0, 2)] as Array[Vector2i]), "bez skoków")


func test_entering_fades_out_and_arriving_fades_in() -> void:
	assert_eq(StairWalk.tint(0, 3, true), Color.WHITE)
	assert_eq(StairWalk.tint(3, 3, true), StairWalk.HIDDEN)
	assert_eq(StairWalk.tint(0, 3, false), StairWalk.HIDDEN)
	assert_eq(StairWalk.tint(3, 3, false), Color.WHITE)
	assert_true(StairWalk.tint(1, 3, true).a > StairWalk.tint(2, 3, true).a, "im głębiej, tym mniej widać")


func test_lift_grows_along_flight_only() -> void:
	var bottom := Vector2i(9, 3)
	assert_eq(StairWalk.lift(bottom, bottom, Vector2i.RIGHT, 11), 0, "dolny stopień na podłodze")
	assert_eq(StairWalk.lift(Vector2i(13, 3), bottom, Vector2i.RIGHT, 11), 44)
	assert_eq(StairWalk.lift(Vector2i(8, 3), bottom, Vector2i.RIGHT, 11), 0, "przed biegiem płasko")
	assert_eq(StairWalk.lift(Vector2i(12, 4), bottom, Vector2i.RIGHT, 11), 0, "obok biegu płasko")


func test_lifts_cover_start_and_every_step() -> void:
	var dirs: Array[Vector2i] = [Vector2i.LEFT, Vector2i.LEFT, Vector2i.LEFT]
	assert_eq(StairWalk.lifts(Vector2i(13, 3), dirs, Vector2i(13, 3), Vector2i.LEFT, -6), [0, -6, -12, -18] as Array[int])
