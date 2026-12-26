extends TestCase
## Zagadki na prawdziwych mapach sztolni: każdą da się rozwiązać, żadna się nie zacina i żadnej nie da się ominąć.

const LEVELS := ["hollow", "hollow_2", "hollow_3"]

static var _puzzles := {}  # wczytanie i przeszukanie map trwa, więc raz na wszystkie testy


func _puzzle(level: String) -> CavePuzzle:
	if not _puzzles.has(level):
		_puzzles[level] = CavePuzzle.new("res://scenes/world/%s.tscn" % level)
	return _puzzles[level]


func test_switches_stand_on_the_floor() -> void:
	for level: String in LEVELS:
		assert_true(_puzzle(level).off_floor.is_empty(), "%s: w ścianie %s" % [level, _puzzle(level).off_floor])
	assert_eq(_puzzle("hollow").gates.size(), 6)
	assert_eq(_puzzle("hollow_2").gates.size(), 3)
	assert_eq(_puzzle("hollow_3").gates.size(), 7)


func test_roots_never_grow_next_to_a_switch() -> void:
	for level: String in LEVELS:
		for cell in _puzzle(level).switch_cells():
			for step in CavePuzzle.STEPS:
				assert_false(_puzzle(level).gates.any(func(g: Rect2i) -> bool: return g.has_point(cell + step)), "%s %s" % [level, cell])
				if not _puzzle(level).lamps.has(cell):
					assert_false(_puzzle(level).channels.any(func(z: Rect2i) -> bool: return z.has_point(cell + step)), "%s %s" % [level, cell])


func test_hero_can_never_get_stuck() -> void:
	for level: String in LEVELS:
		var graph := _puzzle(level).explore()
		assert_true(_puzzle(level).dead_ends(graph).is_empty(), "%s: ślepe stany" % level)


func test_everything_can_be_reached() -> void:
	for level: String in LEVELS:
		var puzzle := _puzzle(level)
		var states := puzzle.explore().keys()
		for thing: String in puzzle.things:
			assert_true(puzzle.reaches(states, puzzle.things[thing]), "%s: %s" % [level, thing])


func test_way_down_needs_the_puzzle() -> void:
	assert_true(_puzzle("hollow").moves_to(_puzzle("hollow").things["ExitDown"]) >= 3, "szyb przy źródle")
	assert_true(_puzzle("hollow_2").moves_to(_puzzle("hollow_2").things["ExitDown"]) >= 6, "szyb w galeriach")
	assert_true(_puzzle("hollow_3").moves_to(_puzzle("hollow_3").things["OldBoar"]) >= 6, "odyniec")


func test_first_shaft_needs_a_spark_carried_back() -> void:
	var puzzle := _puzzle("hollow")
	assert_false(puzzle.reaches(puzzle.explore(false).keys(), puzzle.things["ExitDown"]), "bez zabierania iskier nie da się dojść")
