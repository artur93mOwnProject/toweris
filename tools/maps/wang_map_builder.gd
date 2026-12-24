class_name WangMapBuilder
extends MapBuilder
## Buduje mapę w nowym stylu (grafiki PixelLab): podłoże z kafelków Wang (trawa ↔ ścieżka),
## a drzewa, krzaki, kamienie i kwiaty jako osobne obiekty z cieniami (scenes/world/objects/nature/).
## Ścieżki to zbiór wierzchołków siatki (patrz WangTiles): kratka jest wolna dla obiektów,
## gdy żaden z jej 4 rogów nie leży na ścieżce. Brzeg mapy jest szczelny: z mapy wychodzi się
## tylko przejściami (seal_border + sprawdzenie dziur w report_leaks).

const WANG_TILESET := "res://scenes/world/grass_path_tileset.tres"
const WANG_TILES := preload("res://data/tiles/grass_path_wang.tres")
const WANG_SOURCE := 0

const NPC_DIR := "res://scenes/world/npcs/"
const NATURE_DIR := "res://scenes/world/objects/nature/"
const AMBIENCE_SCENE := "res://scenes/world/ambience/outdoor_ambience.tscn"
const TREE_SCENES := ["tree_oak", "tree_round", "tree_young"]
const BORDER_TREE_SCENES := ["tree_oak", "tree_round", "tree_round"]  # na brzegu więcej dużych koron
const SHRUB_SCENES := ["bush_round", "bush_wide", "rock"]
const DECORATION_SCENES := ["flowers_white", "flowers_yellow", "grass_tuft", "grass_tuft"]
const BORDER_STEP := 3  # co ile kratek drzewo na brzegu mapy
const BORDER_DEPTH := 3  # pas brzegu z lasem (drzewa brzegu stoją w rzędach 1–2, footprint sięga do krawędzi)
const SEAL_SCENE := "bush_round"  # krzak 1×1 zatyka dziury między drzewami na brzegu
const SCATTER_STEP := 3  # siatka losowania drzew w środku mapy

var _decorated := {}  # kratki z kwiatkami i kępkami trawy (nie blokują, ale się nie nakładają)
var _in_view: Array[Vector2i] = []  # kratki, których korony drzew nie mogą zasłonić
var _solid := {}  # kratki, na które bohater naprawdę nie wejdzie (obiekty), bez miejsc tylko zarezerwowanych


func _init(map_name: String, map_size: Vector2i, seed_value := 1) -> void:
	super(map_name, map_size, seed_value, WANG_TILESET)


## Ścieżka przez punkty kontrolne; punkty i szerokość w wierzchołkach siatki (rogach kratek).
func add_path(points: Array[Vector2i], width := 3.0) -> void:
	var bounds := Rect2i(Vector2i.ZERO, size + Vector2i.ONE)  # wierzchołków jest o 1 więcej niż kratek
	for v: Vector2i in PathShape.cells_along(points, width):
		if bounds.has_point(v):
			_path[v] = true


## Prosty kawałek ścieżki z prostokąta wierzchołków (np. 2 wierzchołki szerokości = ścieżka
## wyśrodkowana na kolumnie kratek, jak dróżka spod drzwi).
func add_walkway(vertices: Rect2i) -> void:
	for y in range(vertices.position.y, vertices.end.y):
		for x in range(vertices.position.x, vertices.end.x):
			_path[Vector2i(x, y)] = true


## Maluje całe podłoże: każda kratka dostaje kafelek wg rogów na ścieżce.
func paint_ground() -> void:
	for y in size.y:
		for x in size.x:
			var c := Vector2i(x, y)
			ground.set_cell(c, WANG_SOURCE, WANG_TILES.tile_for(c, _path))


func is_free(cell: Vector2i) -> bool:
	return Rect2i(Vector2i.ZERO, size).has_point(cell) and not _blocked.has(cell) \
			and WangTiles.mask_at(cell, _path) == 0


## Klimat pleneru: światło dnia, cienie chmur, poświata słońca, pyłki (OutdoorAmbience).
func add_ambience(sun_shafts := false) -> void:
	var ambience: Node = (load(AMBIENCE_SCENE) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	if sun_shafts:
		ambience.set("sun_shafts", true)
	root.add_child(ambience)
	ambience.owner = root


## Rezerwuje miejsce (polana, podwórko), ale nigdy na pasie brzegu: tam zawsze rośnie las,
## żeby blokada na brzegu była widoczna (drzewa, krzaki), a nie pustą trawą.
func reserve(rect: Rect2i) -> void:
	var inner := Rect2i(Vector2i.ONE * BORDER_DEPTH, size - Vector2i.ONE * BORDER_DEPTH * 2)
	super(rect.intersection(inner))


## Pilnuje, żeby drzewa posadzone później nie zasłoniły tych kratek koronami (drzwi, postacie, wyjścia).
func keep_in_view(cells: Array[Vector2i]) -> void:
	_in_view.append_array(cells)


## Stawia obiekt natury, jeśli jego footprint (z zapasem `margin` kratek) jest wolny.
func place_nature(scene_name: String, cell: Vector2i, margin := 0) -> bool:
	var obj: MapObject = (load(NATURE_DIR + scene_name + ".tscn") as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	var area := Rect2i(cell + obj.footprint.position, obj.footprint.size).grow(margin)
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			var c := Vector2i(x, y)
			if Rect2i(Vector2i.ZERO, size).has_point(c) and not is_free(c):
				obj.free()
				return false
	obj.position = Grid.to_position(cell)
	if TreeCrown.is_tree(obj) and _in_view.any(func(c: Vector2i) -> bool: return TreeCrown.hides(obj, c)):
		obj.free()
		return false
	root.add_child(obj, true)
	obj.owner = root
	obj.cell = cell
	for c in obj.covered_cells():
		_blocked[c] = true
		_solid[c] = true
	return true


func add_object(scene_path: String, cell: Vector2i) -> MapObject:
	var obj := super(scene_path, cell)
	for c in obj.covered_cells():
		if obj.blocks(c):
			_solid[c] = true
	return obj


## Mieszkaniec z trasą: [scena w npcs/, przystanki, spojrzenia, od flagi, do flagi] (Townsperson).
## Stoi na pierwszym przystanku; trasy pilnuje tests/maps/test_townspeople.gd.
func add_person(entry: Array) -> void:
	var stops: Array[Vector2i] = []
	stops.assign(entry[1])
	var looks: Array[Vector2i] = []
	looks.assign(entry[2])
	var person: Node2D = (load(NPC_DIR + (entry[0] as String) + ".tscn") as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	person.name = (entry[0] as String).to_pascal_case()
	root.add_child(person, true)
	person.owner = root
	person.position = Grid.to_position(stops[0])
	if stops.size() > 1:
		person.set("stops", stops)
	person.set("looks", looks)
	person.set("appears_with", entry[3])
	person.set("leaves_with", entry[4])
	reserve(Rect2i(stops[0], Vector2i.ONE))
	var seen: Array[Vector2i] = []
	for stop in stops:
		_reserved[stop] = true
		_blocked[stop] = true
		seen.append_array([stop, stop + Vector2i.DOWN])
	keep_in_view(seen)


## Kratki przejścia na krawędzi `side`: kratki brzegu, na których jest choć kawałek ścieżki
## (ścieżka to wierzchołki, więc kafelek z rogiem ścieżki też należy do wyjścia).
func edge_area(side: Vector2i) -> Rect2i:
	var area := Rect2i()
	var found := false
	for c in _edge_cells(side):
		if WangTiles.mask_at(c, _path) != 0:
			var one := Rect2i(c, Vector2i.ONE)
			area = area.merge(one) if found else one
			found = true
	return area


func _edge_cells(side: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var along_x := side == Vector2i.UP or side == Vector2i.DOWN
	var fixed := 0 if side == Vector2i.UP or side == Vector2i.LEFT else (size.y - 1 if along_x else size.x - 1)
	for i in (size.x if along_x else size.y):
		cells.append(Vector2i(i, fixed) if along_x else Vector2i(fixed, i))
	return cells


## Zatyka brzeg mapy: każda wolna kratka w pasie `depth` kratek od krawędzi dostaje krzak,
## więc między drzewami brzegu nie ma przejść (ścieżki do wyjść zostają wolne).
func seal_border(depth := 2) -> void:
	for y in size.y:
		for x in size.x:
			var c := Vector2i(x, y)
			var in_band := x < depth or y < depth or x >= size.x - depth or y >= size.y - depth
			if in_band and is_free(c):
				place_nature(SEAL_SCENE, c)


## Wypisuje dziury w brzegu: kratki krawędzi, do których bohater dojdzie ze `start`, a które nie są przejściem.
func report_leaks(start: Vector2i, exits: Array[Rect2i]) -> Array[Vector2i]:
	var walkable := func(c: Vector2i) -> bool: return not _solid.has(c)
	var is_exit := func(c: Vector2i) -> bool: return exits.any(func(e: Rect2i) -> bool: return e.has_point(c))
	var leaks := MapReach.edge_leaks(start, Rect2i(Vector2i.ZERO, size), walkable, is_exit)
	if leaks.is_empty():
		print("Brzeg mapy szczelny: wyjście tylko przejściami")
	else:
		push_warning("Dziury w brzegu mapy (bohater dojdzie do krawędzi poza przejściem): %s" % [leaks])
	return leaks


## Gęsty las wzdłuż brzegów mapy (ścieżki wychodzące za krawędź zostają wolne).
func forest_border() -> void:
	for x in range(1, size.x, BORDER_STEP):
		_border_tree(Vector2i(x, 1 + rng.randi() % 2))
		_border_tree(Vector2i(x, size.y - 1 - rng.randi() % 2))
	for y in range(3, size.y - 2, BORDER_STEP):
		_border_tree(Vector2i(1 + rng.randi() % 2, y))
		_border_tree(Vector2i(size.x - 2 - rng.randi() % 2, y))


func _border_tree(cell: Vector2i) -> void:
	place_nature(BORDER_TREE_SCENES[rng.randi() % BORDER_TREE_SCENES.size()], cell)


## Losowe drzewa w obszarze, nie bliżej niż `margin` kratek od ścieżek, domu i innych drzew.
func scatter_nature_trees(area: Rect2i, chance: float, margin := 1) -> void:
	for y in range(area.position.y, area.end.y, SCATTER_STEP):
		for x in range(area.position.x, area.end.x, SCATTER_STEP):
			if rng.randf() < chance:
				var jitter := Vector2i(rng.randi() % 2, rng.randi() % 2)
				place_nature(TREE_SCENES[rng.randi() % TREE_SCENES.size()], Vector2i(x, y) + jitter, margin)


## Krzaki i kamienie tu i tam (z kratką odstępu od ścieżek i innych obiektów).
func scatter_shrubs(chance: float) -> void:
	for y in range(1, size.y - 1):
		for x in range(1, size.x - 1):
			if rng.randf() < chance:
				place_nature(SHRUB_SCENES[rng.randi() % SHRUB_SCENES.size()], Vector2i(x, y), 1)


## Kwiatki i kępki trawy na wolnej trawie (nie blokują ruchu; rysowane wg Y jak reszta mapy).
func scatter_decorations(chance: float) -> void:
	for y in size.y:
		for x in size.x:
			var c := Vector2i(x, y)
			if is_free(c) and not _reserved.has(c) and not _decorated.has(c) and rng.randf() < chance:
				_add_decoration(DECORATION_SCENES[rng.randi() % DECORATION_SCENES.size()], c)


func _add_decoration(scene_name: String, cell: Vector2i) -> void:
	var deco: Node2D = (load(NATURE_DIR + scene_name + ".tscn") as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	root.add_child(deco, true)  # czytelna nazwa (zob. MapBuilder.add_object)
	deco.owner = root
	deco.position = Grid.to_position(cell)
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			_decorated[cell + Vector2i(dx, dy)] = true
