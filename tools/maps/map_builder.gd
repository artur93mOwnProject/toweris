class_name MapBuilder
extends RefCounted
## Wspólne narzędzie do budowania map z kafelków Ninja Adventure (używane przez tools/maps/build_*.gd).
## Warstwy: Ground (trawa, ścieżki), Decor (kwiatki, bez kolizji), Obstacles (drzewa, blokują ruch).
## Losowość z ustalonym ziarnem: ta sama mapa przy każdym uruchomieniu.

const TILESET_PATH := "res://scenes/world/forest_tileset.tres"
const HERO_SCENE := "res://scenes/hero/hero.tscn"
const MAP_SCRIPT := "res://scripts/world/floor_map.gd"
const EXIT_SCRIPT := "res://scripts/world/map_exit.gd"
const INTRO_SCRIPT := "res://scripts/world/scene_intro.gd"
const STAIR_HINT_SCRIPT := "res://scripts/world/stair_hint.gd"
const STAIR_ARROW := "res://assets/ui/stair_arrow.png"

const FLOOR := 0  # źródło TilesetFloor.png
const NATURE := 1  # źródło TilesetNature.png

const GRASS := Vector2i(0, 12)
const GRASS_VARIANTS := [Vector2i(1, 12), Vector2i(2, 12), Vector2i(3, 12), Vector2i(4, 12), Vector2i(2, 11), Vector2i(3, 11)]
const GRASS_VARIANT_CHANCE := 0.15
const TREES := [Vector2i(0, 0), Vector2i(2, 0), Vector2i(16, 0)]  # lewe górne rogi drzew 2×2
const DECOR := [Vector2i(0, 11), Vector2i(1, 11), Vector2i(2, 11), Vector2i(3, 11),
	Vector2i(0, 10), Vector2i(1, 10), Vector2i(2, 10), Vector2i(3, 10), Vector2i(6, 10)]

var size: Vector2i
var root: Node2D
var ground: TileMapLayer
var decor: TileMapLayer
var obstacles: TileMapLayer
var rng := RandomNumberGenerator.new()

var _path := {}  # komórki ścieżki
var _blocked := {}  # komórki zajęte (drzewa, zarezerwowane miejsca)
var _reserved := {}  # miejsca zarezerwowane (np. pod dom): drzewa trzymają od nich odstęp


func _init(map_name: String, map_size: Vector2i, seed_value := 1, tileset_path := TILESET_PATH) -> void:
	size = map_size
	rng.seed = seed_value
	var tileset: TileSet = load(tileset_path)
	root = Node2D.new()
	root.name = map_name
	root.set_script(load(MAP_SCRIPT))
	root.y_sort_enabled = true  # bohater, potwory i obiekty zasłaniają się wg pozycji Y
	ground = _layer("Ground", tileset)
	decor = _layer("Decor", tileset)
	obstacles = _layer("Obstacles", tileset)


func fill_grass() -> void:
	for y in size.y:
		for x in size.x:
			var variant := rng.randf() < GRASS_VARIANT_CHANCE
			var tile: Vector2i = GRASS_VARIANTS[rng.randi() % GRASS_VARIANTS.size()] if variant else GRASS
			ground.set_cell(Vector2i(x, y), FLOOR, tile)


## Dodaje krętą ścieżkę przez punkty kontrolne (punkt poza mapą = ścieżka wychodzi za krawędź).
func add_path(points: Array[Vector2i], width := 3.0) -> void:
	var bounds := Rect2i(Vector2i.ZERO, size)
	for cell: Vector2i in PathShape.cells_along(points, width):
		if bounds.has_point(cell):
			_path[cell] = true


## Maluje wszystkie dodane ścieżki: najpierw wygładza kształt, potem dobiera krawędzie i narożniki.
func paint_paths() -> void:
	TerrainAutotile.smooth(_path, Rect2i(Vector2i.ZERO, size))
	for cell: Vector2i in _path:
		ground.set_cell(cell, FLOOR, TerrainAutotile.tile_for(cell, _path))


## Prostokąt komórek ścieżki leżących na krawędzi mapy po stronie `side` (np. Vector2i.UP = górna);
## to tam ścieżka wychodzi z mapy, więc tam stawiamy przejście. Pusty, gdy ścieżka tam nie dochodzi.
func edge_area(side: Vector2i) -> Rect2i:
	var area := Rect2i()
	var found := false
	for c: Vector2i in _path:
		var on_edge := (side == Vector2i.UP and c.y == 0) or (side == Vector2i.DOWN and c.y == size.y - 1) \
				or (side == Vector2i.LEFT and c.x == 0) or (side == Vector2i.RIGHT and c.x == size.x - 1)
		if on_edge:
			var one := Rect2i(c, Vector2i.ONE)
			area = area.merge(one) if found else one
			found = true
	return area


## Kratka przybycia przy przejściu na krawędzi: środek obszaru, jeden krok w głąb mapy.
static func arrival_cell(edge: Rect2i, side: Vector2i) -> Vector2i:
	return edge.position + edge.size / 2 - side


## Rezerwuje miejsce (np. pod dom), żeby nie wyrosły tam drzewa ani kwiatki.
func reserve(rect: Rect2i) -> void:
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			_blocked[Vector2i(x, y)] = true
			_reserved[Vector2i(x, y)] = true


func is_free(cell: Vector2i) -> bool:
	return not _blocked.has(cell) and not _path.has(cell)


## Drzewo 2×2 z lewym górnym rogiem w `at`, jeśli wszystkie 4 kratki są wolne.
func tree(at: Vector2i) -> bool:
	for d: Vector2i in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ONE]:
		if not is_free(at + d):
			return false
	var origin: Vector2i = TREES[rng.randi() % TREES.size()]
	for d: Vector2i in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ONE]:
		obstacles.set_cell(at + d, NATURE, origin + d)
		_blocked[at + d] = true
	return true


## Ramka z drzew wokół mapy (tam, gdzie wychodzą ścieżki, zostaje przerwa).
func tree_border(thickness := 2) -> void:
	for y in range(0, size.y, 2):
		for x in range(0, size.x, 2):
			var on_border := x < thickness or y < thickness or x >= size.x - thickness or y >= size.y - thickness
			if on_border:
				tree(Vector2i(x, y))


## Losowe drzewa w obszarze, nie bliżej niż `margin` kratek od ścieżek i zarezerwowanych miejsc
## (drzewa mogą stać tuż obok siebie, tworząc kępy).
func scatter_trees(area: Rect2i, chance: float, margin := 1) -> void:
	for y in range(area.position.y, area.end.y, 2):
		for x in range(area.position.x, area.end.x, 2):
			if rng.randf() < chance and _clear_around(Rect2i(x, y, 2, 2), margin):
				tree(Vector2i(x, y))


func scatter_decor(chance: float) -> void:
	for y in size.y:
		for x in size.x:
			var c := Vector2i(x, y)
			if is_free(c) and rng.randf() < chance:
				decor.set_cell(c, NATURE, DECOR[rng.randi() % DECOR.size()])


## Stawia obiekt (scena z MapObject, także Interactable: postać albo obiekt do obejrzenia) na kratce i rezerwuje jego kratki.
func add_object(scene_path: String, cell: Vector2i) -> MapObject:
	var obj: MapObject = (load(scene_path) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	# Czytelna nazwa (TreeRound, TreeRound2...): automatyczne „@Node2D@N” zapisane w mapie mogą się zderzyć
	# z nazwą węzła dodanego w grze bez nazwy (Godot ich nie sprawdza) i zepsuć drzewo sceny.
	obj.name = scene_path.get_file().get_basename().to_pascal_case()
	root.add_child(obj, true)
	obj.owner = root
	obj.position = Grid.to_position(cell)
	obj.cell = cell
	for c in obj.covered_cells():
		_blocked[c] = true
		_reserved[c] = true
	return obj


## Obraz leżący na ziemi (ring, cień): nad podłożem, pod postaciami. `corner` = lewy górny róg w pikselach.
func add_floor_picture(picture_name: String, texture_path: String, corner: Vector2) -> void:
	var picture := Sprite2D.new()
	picture.name = picture_name
	picture.texture = load(texture_path)
	picture.centered = false
	picture.offset = corner  # węzeł zostaje na (0, 0), więc sortowanie w pionie kładzie go pod wszystkim
	root.add_child(picture)
	var painting := root.get_node_or_null("PlacePainting")
	root.move_child(picture, (painting if painting != null else obstacles).get_index() + 1)
	picture.owner = root


## Stawia potwora (scena z Monster) na kratce; chodzi po warstwach tej mapy.
## Typ Node2D, nie Monster: skrypt narzędzia kompiluje się bez autoloadów (Game), od których zależy Monster.
func add_monster(scene_path: String, node_name: String, cell: Vector2i) -> Node2D:
	var monster: Node2D = (load(scene_path) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	monster.name = node_name
	root.add_child(monster)
	monster.owner = root
	monster.position = Grid.to_position(cell)
	monster.set("ground", ground)
	monster.set("obstacles", obstacles)
	return monster


## Dodaje przejście na inną mapę na kratkach `area` (współrzędne mapy).
## `locked_dialogue_path` niepuste = przejście zamknięte, bohater mówi, dlaczego;
## z `open_flag` zamknięte tylko do czasu ustawienia tej flagi fabularnej.
func add_exit(exit_name: String, area: Rect2i, target_map: String, spawn: Vector2i,
		facing := Vector2i.DOWN, locked_dialogue_path := "", open_flag := "") -> Node2D:
	var exit := Node2D.new()
	exit.name = exit_name
	exit.set_script(load(EXIT_SCRIPT))
	exit.position = Grid.to_position(area.position)
	exit.set("area", Rect2i(Vector2i.ZERO, area.size))
	exit.set("target_map", target_map)
	exit.set("spawn_cell", spawn)
	exit.set("spawn_facing", facing)
	exit.set("open_flag", open_flag)
	if not locked_dialogue_path.is_empty():
		exit.set("locked_dialogue", load(locked_dialogue_path))
	root.add_child(exit)
	exit.owner = root
	return exit


## Schody na inną mapę: przejście z krokami po stopniach (MapExit.walk_in, arrival_walk, StairWalk).
## `walk_in_lift` i `arrival_lift`: wysokości bohatera na trasach (StairWalk.lifts), żeby szedł po stopniach.
func add_stairs(exit_name: String, area: Rect2i, target_map: String, spawn: Vector2i, facing: Vector2i,
		walk_in: Array[Vector2i], arrival_walk: Array[Vector2i],
		walk_in_lift: Array[int] = [], arrival_lift: Array[int] = []) -> void:
	var exit := add_exit(exit_name, area, target_map, spawn, facing)
	exit.set("walk_in", walk_in)
	exit.set("arrival_walk", arrival_walk)
	exit.set("walk_in_lift", walk_in_lift)
	exit.set("arrival_lift", arrival_lift)
	var hint := Sprite2D.new()  # strzałka: tu wejść, w tę stronę iść
	hint.name = "Hint"
	hint.set_script(load(STAIR_HINT_SCRIPT))
	hint.texture = load(STAIR_ARROW)
	hint.position = Vector2(area.size - Vector2i.ONE) * Grid.TILE_SIZE / 2.0  # środek obszaru przejścia
	hint.set("direction", walk_in[0])
	exit.add_child(hint)
	hint.owner = root


## Dialog na wejście na mapę; z `once_flag` tylko za pierwszym razem w grze, z `needs_flag` dopiero od tej flagi.
func add_intro(dialogue_path: String, once_flag := "", needs_flag := "") -> void:
	var intro := Node.new()
	intro.name = "Intro"
	intro.set_script(load(INTRO_SCRIPT))
	intro.set("dialogue", load(dialogue_path))
	intro.set("once_flag", once_flag)
	intro.set("needs_flag", needs_flag)
	root.add_child(intro, true)
	intro.owner = root


## Widok zagadki ze światłem: promienie, pokazanie dalekiej zmiany i iskry bohatera (`sparks`, tylko przy zwykłych latarniach).
func add_puzzle_views(sparks := true) -> void:
	for view: Array in [["SparkOrbit", Node2D, "spark_orbit"], ["BeamView", Node2D, "beam_view"], ["FarView", Node, "far_view"]]:
		if view[0] == "SparkOrbit" and not sparks:
			continue
		var node: Node = view[1].new()
		node.name = view[0]
		node.set_script(load("res://scripts/puzzles/%s.gd" % view[2]))
		root.add_child(node)
		node.owner = root


func add_hero(cell: Vector2i) -> void:
	var hero: Node2D = (load(HERO_SCENE) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	root.add_child(hero)
	hero.owner = root
	hero.position = Grid.to_position(cell)
	hero.set("ground", ground)
	hero.set("obstacles", obstacles)


func save(scene_path: String) -> void:
	var packed := PackedScene.new()
	var err := packed.pack(root)
	assert(err == OK, "Nie spakowano sceny")
	err = ResourceSaver.save(packed, scene_path)
	assert(err == OK, "Nie zapisano sceny")
	print("Zapisano ", scene_path)
	root.free()


func _clear_around(rect: Rect2i, margin: int) -> bool:
	var grown := rect.grow(margin)
	for y in range(grown.position.y, grown.end.y):
		for x in range(grown.position.x, grown.end.x):
			var c := Vector2i(x, y)
			if _path.has(c) or _reserved.has(c):
				return false
	return true


func _layer(layer_name: String, tileset: TileSet) -> TileMapLayer:
	var layer := TileMapLayer.new()
	layer.name = layer_name
	layer.tile_set = tileset
	root.add_child(layer)
	layer.owner = root
	return layer
