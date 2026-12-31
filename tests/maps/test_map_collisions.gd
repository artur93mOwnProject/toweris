extends TestCase
## Strażnik kolizji wszystkich map gry (scenes/world/*.tscn z bohaterem):
## z mapy wychodzi się tylko przejściami (brak dziur w brzegu, np. przerw między drzewami)
## i do każdego przejścia da się dojść ze startu. Test nie przejdzie, dopóki mapa łamie te zasady.
## Każde wejście na mapę (przejście z innej mapy, koniec intro) stawia bohatera na wolnej kratce,
## z której dojdzie dalej (nie w ścianie, meblu ani zamkniętym kącie).

const MAPS_DIR := "res://scenes/world"
const INTRO := preload("res://scenes/intro/intro.tscn")


func test_every_map_border_is_sealed() -> void:
	for path in _map_paths():
		var map := (load(path) as PackedScene).instantiate()
		var collision := MapCollision.new(map)
		if collision.has_hero:
			assert_eq(collision.leaks(), [] as Array[Vector2i], "%s: dziury w brzegu (bohater wyjdzie poza przejściem)" % path.get_file())
		map.free()


func test_every_exit_is_reachable_from_start() -> void:
	for path in _map_paths():
		var map := (load(path) as PackedScene).instantiate()
		var collision := MapCollision.new(map)
		if collision.has_hero:
			assert_eq(collision.unreachable_exits(), [] as Array[String], "%s: przejścia, do których nie da się dojść" % path.get_file())
		map.free()


func test_hero_starts_on_walkable_cell() -> void:
	for path in _map_paths():
		var map := (load(path) as PackedScene).instantiate()
		var collision := MapCollision.new(map)
		if collision.has_hero:
			assert_true(collision.is_walkable(collision.hero_cell), "%s: bohater startuje na zablokowanej kratce" % path.get_file())
		map.free()


func test_every_arrival_is_free_and_connected() -> void:
	var arrivals: Array[Array] = []  # [mapa docelowa, kratka, skąd]
	for path in _map_paths():
		var map := (load(path) as PackedScene).instantiate()
		for child in map.get_children():
			if child is MapExit and not child.target_map.is_empty():
				var arrival_map: String = path if child.is_ending else child.target_map  # po końcu dema gracz wraca na tę mapę
				arrivals.append([arrival_map, child.spawn_cell, "%s/%s" % [path.get_file(), child.name]])
		map.free()
	var intro := INTRO.instantiate()
	arrivals.append([intro.next_map, intro.next_spawn, "intro"])
	intro.free()
	for arrival in arrivals.filter(func(a: Array) -> bool: return ResourceLoader.exists(a[0])):  # przejście może czekać na mapę, której jeszcze nie ma
		_assert_arrival(arrival[0], arrival[1], arrival[2])


## Schody: trasy to pojedyncze kroki, wejście startuje z kratki przejścia, przybycie zaczyna się na mapie docelowej.
func test_stair_walks_are_single_steps_inside_maps() -> void:
	for path in _map_paths():
		var map := (load(path) as PackedScene).instantiate()
		for child in map.get_children():
			if child is MapExit and not (child.walk_in.is_empty() and child.arrival_walk.is_empty()):
				var where := "%s/%s" % [path.get_file(), child.name]
				assert_true(StairWalk.is_valid(child.walk_in) and StairWalk.is_valid(child.arrival_walk), "%s: same pojedyncze kroki" % where)
				assert_false(child.walk_in.is_empty() or child.arrival_walk.is_empty(), "%s: schody mają obie trasy" % where)
				var target := (load(child.target_map) as PackedScene).instantiate()
				var bounds := MapCollision.new(target).bounds
				assert_true(bounds.has_point(StairWalk.start_for(child.spawn_cell, child.arrival_walk)), "%s: przybycie zaczyna się na mapie" % where)
				target.free()
		map.free()


func _assert_arrival(target: String, cell: Vector2i, from: String) -> void:
	var map := (load(target) as PackedScene).instantiate()
	var collision := MapCollision.new(map)
	var where := "%s -> %s %s" % [from, target.get_file(), cell]
	assert_true(collision.is_walkable(cell) and not collision.is_exit(cell), "%s: kratka zajęta albo w przejściu" % where)
	var reach := MapReach.reachable(collision.hero_cell, collision.bounds, collision.is_passable)
	assert_true(reach.has(cell), "%s: z tej kratki nie dojdzie do reszty mapy" % where)
	map.free()


func _map_paths() -> PackedStringArray:
	var paths := PackedStringArray()
	for file in DirAccess.get_files_at(MAPS_DIR):
		if file.ends_with(".tscn"):
			paths.append(MAPS_DIR.path_join(file))
	return paths
