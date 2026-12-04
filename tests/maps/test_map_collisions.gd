extends TestCase
## Strażnik kolizji wszystkich map gry (scenes/world/*.tscn z bohaterem):
## z mapy wychodzi się tylko przejściami (brak dziur w brzegu, np. przerw między drzewami)
## i do każdego przejścia da się dojść ze startu. Test nie przejdzie, dopóki mapa łamie te zasady.

const MAPS_DIR := "res://scenes/world"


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


func _map_paths() -> PackedStringArray:
	var paths := PackedStringArray()
	for file in DirAccess.get_files_at(MAPS_DIR):
		if file.ends_with(".tscn"):
			paths.append(MAPS_DIR.path_join(file))
	return paths
