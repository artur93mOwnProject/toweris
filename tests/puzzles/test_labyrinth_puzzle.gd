extends TestCase
## Zagadki labiryntu na prawdziwych mapach: da się je przejść we dwóch, nie da się samemu i nigdy nie można utknąć.

const FORWARD := {"labyrinth_1": "ExitOn", "labyrinth_2": "ExitOn", "labyrinth_3": "ExitDoor"}
const LEAST_MOVES := {"labyrinth_1": 7, "labyrinth_2": 14, "labyrinth_3": 7}
const OUT_OF_REACH: Array[String] = ["CreviceLever", "CreviceWestLever", "CreviceEastLever"]  ## w niszach, tylko dla Asebiego

static var _puzzles := {}  # przeszukanie map trwa, więc raz na wszystkie testy
static var _graphs := {}


func _puzzle(level: String) -> PairPuzzle:
	if not _puzzles.has(level):
		_puzzles[level] = PairPuzzle.new("res://scenes/world/%s.tscn" % level, FORWARD[level])
	return _puzzles[level]


func _graph(level: String) -> Dictionary:
	if not _graphs.has(level):
		_graphs[level] = _puzzle(level).explore()
	return _graphs[level]


func test_plates_and_switches_stand_on_the_floor() -> void:
	for level: String in FORWARD:
		assert_eq(_puzzle(level).misplaced(), [] as Array[String], level)


func test_pair_can_always_finish() -> void:
	for level: String in FORWARD:
		var puzzle := _puzzle(level)
		assert_true(_graph(level).size() > 10, "%s: stanów %d" % [level, _graph(level).size()])
		var stuck := puzzle.stuck(_graph(level), puzzle.won)
		assert_true(stuck.is_empty(), "%s: ślepe stany %s" % [level, stuck.slice(0, 3)])


func test_hero_can_always_go_back_to_the_entrance() -> void:
	for level: String in FORWARD:
		var puzzle := _puzzle(level)
		var stuck := puzzle.stuck(_graph(level), func(state: Array) -> bool: return puzzle.is_near(state, puzzle.start))
		assert_true(stuck.is_empty(), "%s: bez powrotu %s" % [level, stuck.slice(0, 3)])


func test_way_on_needs_both() -> void:
	for level: String in FORWARD:
		var puzzle := _puzzle(level)
		assert_true(puzzle.goal_needs_pair, "%s: wyjście tylko we dwoje" % level)
		var alone := puzzle.explore(false).keys()
		assert_false(alone.any(func(state: Array) -> bool: return puzzle.is_near(state, puzzle.goal)), "%s: sam by przeszedł" % level)


func test_puzzles_take_some_thought() -> void:
	for level: String in FORWARD:
		var way := _puzzle(level).shortest_win()
		assert_true(way.size() > LEAST_MOVES[level], "%s: %d ruchów, %s" % [level, way.size() - 1, way])


func test_everything_can_be_reached() -> void:
	for level: String in FORWARD:
		var puzzle := _puzzle(level)
		for thing: String in puzzle.things:
			if not OUT_OF_REACH.has(thing):
				assert_true(_graph(level).keys().any(func(state: Array) -> bool: return puzzle.is_near(state, puzzle.things[thing])),
						"%s: %s" % [level, thing])
