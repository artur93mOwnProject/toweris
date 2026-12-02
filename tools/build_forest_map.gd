extends SceneTree
## Jednorazowo buduje TileSet i startową mapę lasu (piętro 1).
## Dalej mapę edytujemy już w edytorze Godota, malując kafelkami.
##
## Uruchomienie (z katalogu projektu):
##   godot --headless --path . --script res://tools/build_forest_map.gd
## Nie nadpisze istniejącej mapy; żeby wygenerować od nowa, dodaj na końcu: -- --force

const TILESET_PATH := "res://scenes/world/forest_tileset.tres"
const SCENE_PATH := "res://scenes/world/forest_1.tscn"
const HERO_SCENE := "res://scenes/hero/hero.tscn"
const SLIME_SCENE := "res://scenes/monsters/slime.tscn"
const FLOOR_SCRIPT := "res://scripts/world/floor_map.gd"
const SLIME_SPOTS := [Vector2i(17, 20), Vector2i(26, 12), Vector2i(10, 6), Vector2i(32, 18), Vector2i(12, 14)]

const FLOOR := 0  # TilesetFloor.png
const NATURE := 1  # TilesetNature.png

const W := 40
const H := 26
const PATH_X := 21  # środek ścieżki (3 kratki szerokości); ścieżka biegnie z dołu na górę (wyjście wyżej będzie na górze)

const GRASS := Vector2i(0, 12)
const GRASS_VARIANTS := [Vector2i(1, 12), Vector2i(2, 12), Vector2i(3, 12), Vector2i(4, 12), Vector2i(2, 11), Vector2i(3, 11)]
# Ścieżka 3 kratki szerokości: lewa krawędź, środek, prawa krawędź
const PATH_MID := [Vector2i(0, 8), Vector2i(1, 8), Vector2i(2, 8)]
const PATH_BOTTOM := [Vector2i(0, 9), Vector2i(1, 9), Vector2i(2, 9)]
const TREES := [Vector2i(0, 0), Vector2i(2, 0), Vector2i(16, 0)]  # lewe górne rogi drzew 2x2
const DECOR := [Vector2i(0, 11), Vector2i(1, 11), Vector2i(2, 11), Vector2i(3, 11),
	Vector2i(0, 10), Vector2i(1, 10), Vector2i(2, 10), Vector2i(3, 10), Vector2i(6, 10)]


func _initialize() -> void:
	var force := "--force" in OS.get_cmdline_user_args()
	if FileAccess.file_exists(SCENE_PATH) and not force:
		push_error("Mapa %s już istnieje. Użyj -- --force, żeby ją nadpisać." % SCENE_PATH)
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://scenes/world"))
	var tileset := _build_tileset()
	_build_scene(tileset)
	quit()


func _build_tileset() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(16, 16)
	ts.add_source(_atlas("res://assets/tiles/TilesetFloor.png"), FLOOR)
	ts.add_source(_atlas("res://assets/tiles/TilesetNature.png"), NATURE)
	var err := ResourceSaver.save(ts, TILESET_PATH, ResourceSaver.FLAG_CHANGE_PATH)
	assert(err == OK, "Nie zapisano TileSetu")
	print("Zapisano ", TILESET_PATH)
	return load(TILESET_PATH)  # scena ma używać pliku .tres, a nie własnej kopii


func _atlas(path: String) -> TileSetAtlasSource:
	var src := TileSetAtlasSource.new()
	src.texture = load(path)
	src.texture_region_size = Vector2i(16, 16)
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	for y in img.get_height() / 16:
		for x in img.get_width() / 16:
			if not img.get_region(Rect2i(x * 16, y * 16, 16, 16)).is_invisible():
				src.create_tile(Vector2i(x, y))
	return src


func _build_scene(tileset: TileSet) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1  # ta sama mapa przy każdym uruchomieniu

	var root := Node2D.new()
	root.name = "Forest1"
	root.set_script(load(FLOOR_SCRIPT))
	root.y_sort_enabled = true  # bohater i potwory zasłaniają się wg pozycji Y
	var ground := _layer("Ground", tileset, root)
	var decor := _layer("Decor", tileset, root)
	var obstacles := _layer("Obstacles", tileset, root)

	var blocked := {}  # komórki zajęte przez drzewa

	# Trawa
	for y in H:
		for x in W:
			var tile: Vector2i = GRASS if rng.randf() > 0.15 else GRASS_VARIANTS[rng.randi() % GRASS_VARIANTS.size()]
			ground.set_cell(Vector2i(x, y), FLOOR, tile)

	# Ścieżka z dołu do wyjścia na górze
	for y in H - 2:
		var row: Array = PATH_BOTTOM if y == H - 3 else PATH_MID
		for i in 3:
			ground.set_cell(Vector2i(PATH_X - 1 + i, y), FLOOR, row[i])

	# Ramka z drzew (z przerwą na ścieżkę u góry)
	for x in range(0, W, 2):
		if x != PATH_X - 1 and x != PATH_X + 1:
			_tree(obstacles, blocked, Vector2i(x, 0), TREES[rng.randi() % TREES.size()])
		_tree(obstacles, blocked, Vector2i(x, H - 2), TREES[rng.randi() % TREES.size()])
	for y in range(2, H - 2, 2):
		_tree(obstacles, blocked, Vector2i(0, y), TREES[rng.randi() % TREES.size()])
		_tree(obstacles, blocked, Vector2i(W - 2, y), TREES[rng.randi() % TREES.size()])

	# Drzewa w środku lasu (z dala od ścieżki i miejsca startu)
	for y in range(2, H - 2, 2):
		for x in range(2, W - 2, 2):
			var near_path := x + 1 >= PATH_X - 2 and x <= PATH_X + 2
			var near_start := y >= H - 6 and absi(x - PATH_X) <= 6
			if not near_path and not near_start and rng.randf() < 0.28:
				_tree(obstacles, blocked, Vector2i(x, y), TREES[rng.randi() % TREES.size()])

	# Kwiatki i krzaczki (nie blokują)
	for y in H:
		for x in W:
			var c := Vector2i(x, y)
			if absi(x - PATH_X) > 1 and not blocked.has(c) and rng.randf() < 0.07:
				decor.set_cell(c, NATURE, DECOR[rng.randi() % DECOR.size()])

	# Bohater na końcu ścieżki
	var hero: Node2D = (load(HERO_SCENE) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	root.add_child(hero)
	hero.owner = root
	hero.position = Vector2(PATH_X * 16 + 8, (H - 3) * 16 + 8)
	hero.set("ground", ground)
	hero.set("obstacles", obstacles)

	# Slime'y (na najbliższej wolnej kratce od zaplanowanego miejsca)
	var slime_scene := load(SLIME_SCENE) as PackedScene
	for spot: Vector2i in SLIME_SPOTS:
		var c := _nearest_free(spot, blocked)
		var slime: Node2D = slime_scene.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
		slime.name = "Slime%d" % (SLIME_SPOTS.find(spot) + 1)
		root.add_child(slime)
		slime.owner = root
		slime.position = Vector2(c * 16) + Vector2(8, 8)
		slime.set("ground", ground)
		slime.set("obstacles", obstacles)
		blocked[c] = true

	var packed := PackedScene.new()
	var err := packed.pack(root)
	assert(err == OK, "Nie spakowano sceny")
	err = ResourceSaver.save(packed, SCENE_PATH)
	assert(err == OK, "Nie zapisano sceny")
	print("Zapisano ", SCENE_PATH)
	root.free()


func _layer(layer_name: String, tileset: TileSet, root: Node) -> TileMapLayer:
	var layer := TileMapLayer.new()
	layer.name = layer_name
	layer.tile_set = tileset
	root.add_child(layer)
	layer.owner = root
	return layer


func _tree(layer: TileMapLayer, blocked: Dictionary, at: Vector2i, atlas_origin: Vector2i) -> void:
	for dy in 2:
		for dx in 2:
			var d := Vector2i(dx, dy)
			layer.set_cell(at + d, NATURE, atlas_origin + d)
			blocked[at + d] = true


func _nearest_free(spot: Vector2i, blocked: Dictionary) -> Vector2i:
	for r in 6:
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var c := spot + Vector2i(dx, dy)
				if not blocked.has(c) and c.x > 1 and c.y > 1 and c.x < W - 2 and c.y < H - 2:
					return c
	return spot
