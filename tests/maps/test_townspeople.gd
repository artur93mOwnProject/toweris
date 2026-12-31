extends TestCase
## Mieszkańcy na wszystkich mapach: każda trasa jest do przejścia, nikt nie staje w przejściu ani na kratce
## przybycia bohatera i nikt, stojąc na przystanku, nie zamyka mu drogi.

const MAPS_DIR := "res://scenes/world/"
const KOHAKU := "res://scenes/world/kohaku.tscn"
const KOHAKU_CROWD := 12
const KOHAKU_WALKERS := 5  ## więcej chodzących to bezładny tłum (projektant, 2026-12-27)
const MIN_GAP := 3.0  ## kratki między stojącymi osobami
const ANIMALS: Array[String] = ["Dog", "Cat", "Hen"]
const NEEDED: Array[String] = ["south", "east", "north", "west"]

const DAWN := "exam_dawn"  ## o świcie pary stoją blisko siebie
var _arrivals := {}  # ścieżka mapy -> kratki, na których pojawia się bohater


func before_each() -> void:
	_arrivals = {}
	for path in _maps():
		var map := (load(path) as PackedScene).instantiate()
		for child in map.get_children():
			if child is MapExit and not child.target_map.is_empty():
				_arrivals.get_or_add(child.target_map, {})[child.spawn_cell] = true
		map.free()


func test_routes_are_walkable_and_never_block_the_hero() -> void:
	for path in _maps():
		var map := (load(path) as PackedScene).instantiate()
		var people := map.get_children().filter(func(n: Node) -> bool: return n is Townsperson)
		if not people.is_empty():
			_check_map(path, map, people)
		map.free()


func test_everyone_has_all_directions() -> void:
	for path in _maps():
		var map := (load(path) as PackedScene).instantiate()
		for child in map.get_children():
			if child is Townsperson:
				for direction in NEEDED:
					assert_true(child.frames.has_animation(Hero.IDLE + direction), "%s: %s" % [child.name, direction])
				if child.stops.size() > 1:
					assert_true(child.frames.get_frame_count(Hero.WALK + "south") > 1, "%s chodzi bez animacji" % child.name)
		map.free()


func test_kohaku_is_crowded() -> void:
	var map := (load(KOHAKU) as PackedScene).instantiate()
	var people := map.get_children().filter(func(n: Node) -> bool: return n is Townsperson and n.appears_with.is_empty())
	assert_true(people.size() >= KOHAKU_CROWD, "mieszkańców: %d" % people.size())
	map.free()


func test_kohaku_walkers_are_few() -> void:
	var map := (load(KOHAKU) as PackedScene).instantiate()
	var walkers := map.get_children().filter(func(n: Node) -> bool: return n is Townsperson and n.stops.size() > 1)
	assert_true(walkers.size() <= KOHAKU_WALKERS, "chodzi: %d" % walkers.size())
	map.free()


## Na rynku nikt nie stoi drugiemu na głowie (projektant, 2026-12-27): stojący ludzie trzymają odstęp.
func test_people_stand_apart() -> void:
	for path in _maps():
		var map := (load(path) as PackedScene).instantiate()
		var still := map.get_children().filter(func(n: Node) -> bool: return n is Townsperson and n.stops.size() < 2 and n.appears_with != DAWN)
		for a: Townsperson in still:
			for b: Townsperson in still:
				if a.get_index() < b.get_index() and a.appears_with == b.appears_with and not _is_animal(a) and not _is_animal(b):
					var gap := Vector2(Grid.to_cell(a.position) - Grid.to_cell(b.position)).length()
					assert_true(gap >= MIN_GAP, "%s: %s i %s, odstęp %.1f" % [path.get_file(), a.name, b.name, gap])
		map.free()


func _is_animal(person: Townsperson) -> bool:
	return ANIMALS.any(func(animal: String) -> bool: return String(person.name).begins_with(animal))


func _check_map(path: String, map: Node, people: Array[Node]) -> void:
	var where := path.get_file()
	for person: Townsperson in people:
		map.remove_child(person)  # bez tłumu: zostają same stałe przeszkody
	var still := people.filter(func(p: Townsperson) -> bool: return p.stops.size() < 2)
	var posts := {}
	for person: Townsperson in still:
		posts[Grid.to_cell(person.position)] = true
	var collision := MapCollision.new(map)
	var nodes: Array[Node] = []
	for child in map.get_children():
		if child is MapObject:
			child.cell = Grid.to_cell(child.position)
		if child is MapObject or child is MapExit:
			nodes.append(child)
	var walls := Townsperson.walls(nodes)
	var can_walk := func(c: Vector2i) -> bool: return not walls.has(c) and collision.is_walkable(c)
	var open := MapReach.reachable(collision.hero_cell, collision.bounds,
			func(c: Vector2i) -> bool: return collision.is_walkable(c) and not posts.has(c))
	for person: Townsperson in people:
		var stops: Array[Vector2i] = person.stops.duplicate()
		if stops.size() < 2:
			stops = [Grid.to_cell(person.position)]
		assert_eq(Grid.to_cell(person.position), stops[0], "%s: %s zaczyna na pierwszym przystanku" % [where, person.name])
		for i in stops.size():
			var at := "%s: %s na %s" % [where, person.name, stops[i]]
			if person.reach_cells.is_empty():  # z reach_cells stoi za ladą, czyli wśród mebli
				assert_true(can_walk.call(stops[i]), at + " stoi w przeszkodzie")
			assert_false((_arrivals.get(path, {}) as Dictionary).has(stops[i]), at + " stoi tam, gdzie pojawia się bohater")
			_assert_does_not_cut(at, stops[i], open)
			if stops.size() > 1:
				assert_false(StrollPlan.find_path(stops[i], stops[(i + 1) % stops.size()], can_walk).is_empty(), at + " nie ma drogi dalej")
		person.free()


## Bez kratki przystanku bohater dojdzie wszędzie tam, gdzie wcześniej.
func _assert_does_not_cut(at: String, stop: Vector2i, open: Dictionary) -> void:
	var start: Vector2i = open.keys()[0]
	if start == stop:
		return
	var left := MapReach.reachable(start, Rect2i(-100, -100, 400, 400), func(c: Vector2i) -> bool: return open.has(c) and c != stop)
	assert_true(left.size() >= open.size() - 1, at + " zamyka bohaterowi drogę")


func _maps() -> Array[String]:
	var paths: Array[String] = []
	for file in DirAccess.get_files_at(MAPS_DIR):
		if file.ends_with(".tscn"):
			paths.append(MAPS_DIR + file)
	return paths
