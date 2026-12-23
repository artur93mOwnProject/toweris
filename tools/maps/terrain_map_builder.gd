class_name TerrainMapBuilder
extends VillageMapBuilder
## Mapa z terenami z kafelków PixelLab (morze, korzenie, las, klify, śnieg, pustkowie) o nieregularnych brzegach
## (TerrainShape). Wspólna podstawa mapy świata i plenerów (staw, skałki).
## Kratka łączy najwyżej dwa tereny, dlatego add_terrain odsuwa nowy teren od wcześniejszych: kolejność = ważność.

const WORLD_TILESET := "res://scenes/world/world_tileset.tres"
const PATTERNS := "res://data/tiles/%s_patterns.tres"
## Kolejność = numer źródła w TileSet (0 to droga).
const TERRAINS: Array[String] = ["sea", "root", "forest", "cliff", "snow", "waste"]
const LOW_TERRAINS: Array[String] = ["sea", "snow", "waste"]  ## w ich zestawach trawa jest terenem wysokim
const WALKABLE: Array[String] = ["snow", "waste"]
const MIN_PATH := 6  ## krótsze skrawki drogi (np. odcięte przez rzekę) znikają
const BLOB_WAVES := 0.4  ## jak mocno falują brzegi kęp (część promienia)
const MIN_PATCH := 10  ## mniejsze skrawki terenu (wierzchołki) znikają
const EDGE_GAP := Vector2i(3, 4)  ## odstęp drzew na dole mapy (od, do)
const WOODS_STEP := Vector2i(2, 2)  ## co ile kratek drzewo w kępie lasu
const UNDERGROWTH_SCENES: Array[String] = ["bush_round", "bush_round", "bush_wide"]
const THICKET_TREES := 0.6  ## szansa na drzewo na wolnej kratce gęstwiny (mniej niż 1, żeby pnie nie stały w rzędach)
const THICKET_UNDERGROWTH := 0.4  ## szansa na krzak między pniami gęstwiny

var _terrain := {}  # nazwa terenu -> zbiór wierzchołków
var _taken := {}  # wierzchołki zajęte przez wszystkie dotychczasowe tereny i drogi
var overscan := 0  ## o ile wierzchołków teren może wystawać za mapę, żeby na krawędzi nie miał brzegu
var _painted := {}  # kratka -> teren (kontrola, że tereny się nie nakładają)


func _init(map_name: String, map_size: Vector2i, seed_value := 1) -> void:
	super(map_name, map_size, seed_value)
	var tileset: TileSet = load(WORLD_TILESET)
	for layer: TileMapLayer in [ground, decor, obstacles]:
		layer.tile_set = tileset


## Wierzchołki siatki całej mapy (o 1 więcej niż kratek).
func vertices() -> Rect2i:
	return Rect2i(Vector2i.ZERO, size + Vector2i.ONE)


## Obszar, w którym powstają kształty terenu: mapa z zapasem `overscan`.
func terrain_bounds() -> Rect2i:
	return vertices().grow(overscan)


## Dodaje teren na wierzchołkach `cells`, z pasem trawy od wszystkiego, co dodano wcześniej.
func add_terrain(terrain: String, cells: Dictionary) -> void:
	TerrainShape.keep_away(cells, _taken)
	var patterns := _patterns(terrain)
	if patterns.tall:
		TerrainShape.keep_away(cells, _shifted_up(_taken))  # ściana zajmuje jeszcze rząd niżej
		TerrainShape.smooth(cells, terrain_bounds())
	_terrain[terrain] = cells
	_taken.merge(TerrainShape.with_wall(cells) if patterns.tall else cells)


## Zamyka drogi: tereny dodane później je omijają, a droga nie wchodzi na wcześniejsze.
func settle_paths() -> void:
	TerrainShape.keep_away(_path, _taken)
	TerrainShape.drop_specks(_path, MIN_PATH)
	_taken.merge(_path)


## Strumień może przecinać drogi (tam stawia się mostek), a tereny i góry dodane później go omijają.
func add_stream(x_by_row: Callable, width_by_row: Callable) -> void:
	super(x_by_row, width_by_row)
	_taken.merge(_water)


## Trzyma miejsce (np. dom z przejściem dookoła) z dala od terenów i gór dodanych później.
func keep_clear(cells: Rect2i) -> void:
	for y in range(cells.position.y, cells.end.y + 1):  # wierzchołków jest o 1 więcej niż kratek
		for x in range(cells.position.x, cells.end.x + 1):
			_taken[Vector2i(x, y)] = true


func paint_ground() -> void:
	super()
	for i in TERRAINS.size():
		if not _terrain.has(TERRAINS[i]):
			continue
		var cells: Dictionary = _terrain[TERRAINS[i]]
		var patterns := _patterns(TERRAINS[i])
		for y in size.y:
			for x in size.x:
				var c := Vector2i(x, y)
				if patterns.covers(c, cells):
					_paint(c, TERRAINS[i], i + 1, patterns.tile_for(c, cells))


## Kępy terenu z listy [środek, półosie], zlane w jeden kształt o pofalowanym brzegu.
func blobs(specs: Array, noise: FastNoiseLite, waves := BLOB_WAVES) -> Dictionary:
	var cells := {}
	for spec: Array in specs:
		cells.merge(TerrainShape.blob(spec[0], spec[1], noise, waves, terrain_bounds()))
	TerrainShape.drop_specks(cells, MIN_PATCH)
	return cells


## Najwyższa kratka terenu w kolumnie `x`, w rzędach `rows` (x = od, y = do); -1, gdy go tam nie ma.
func terrain_top(terrain: String, x: int, rows: Vector2i) -> int:
	for y in range(rows.x, rows.y + 1):
		if _patterns(terrain).covers(Vector2i(x, y), _terrain[terrain]):
			return y
	return -1


## Najniższa kratka terenu (np. ściany klifu) w kolumnie `x`, w rzędach `rows`; -1, gdy go tam nie ma.
func terrain_foot(terrain: String, x: int, rows: Vector2i) -> int:
	for y in range(rows.y, rows.x, -1):
		if _patterns(terrain).covers(Vector2i(x, y), _terrain[terrain]):
			return y
	return -1


## Wylot w ścianie terenu (tunel pod korzeniem): kafelek zostaje w Ground, ale da się na niego wejść.
func open_cell(cell: Vector2i) -> void:
	obstacles.erase_cell(cell)
	_blocked.erase(cell)
	_solid.erase(cell)


## Obiekt tylko na wolnych kratkach; na wodzie, klifie, ścieżce albo innym obiekcie zgłasza błąd.
func add_checked(scene_path: String, cell: Vector2i) -> void:
	var probe: MapObject = (load(scene_path) as PackedScene).instantiate()
	probe.cell = cell
	var taken := probe.covered_cells().filter(func(c: Vector2i) -> bool: return not is_free(c))
	probe.free()
	if not taken.is_empty():
		push_error("%s na %s: zajęte kratki %s" % [scene_path.get_file(), cell, taken])
	add_object(scene_path, cell)


## Gęste kępy drzew na kratkach `cells` (kształt z TerrainShape), z rzędami przesuniętymi, żeby nie było siatki.
func fill_woods(cells: Dictionary) -> void:
	for y in range(0, size.y, WOODS_STEP.y):
		for x in range(0, size.x, WOODS_STEP.x):
			var c := Vector2i(x + rng.randi() % 2, y + rng.randi() % 2)
			if cells.has(c):
				place_nature(BORDER_TREE_SCENES[rng.randi() % BORDER_TREE_SCENES.size()], c)


## Gęstwina: drzewa tak ciasno, jak pozwalają pnie, a w lukach między nimi krzaki (podszyt).
func fill_thicket(cells: Dictionary) -> void:
	for scenes: Array in [BORDER_TREE_SCENES, UNDERGROWTH_SCENES]:
		var chance := THICKET_TREES if scenes == BORDER_TREE_SCENES else THICKET_UNDERGROWTH
		for y in size.y:
			for x in size.x:
				var c := Vector2i(x, y)
				if cells.has(c) and rng.randf() < chance:
					place_nature(scenes[rng.randi() % scenes.size()], c)


## Drzewa na samym dole mapy w nierównych odstępach, żeby `seal_border` nie zrobił tam prostego żywopłotu.
func plant_south_edge() -> void:
	var x := 0
	while x < size.x:
		place_nature(BORDER_TREE_SCENES[rng.randi() % BORDER_TREE_SCENES.size()], Vector2i(x, size.y - 1))
		x += rng.randi_range(EDGE_GAP.x, EDGE_GAP.y)


func _paint(cell: Vector2i, terrain: String, source: int, tile: Vector2i) -> void:
	if tile == WangPatterns.NONE:
		push_warning("Brak kafelka %s na kratce %s" % [terrain, cell])
		return
	if _painted.has(cell):
		push_warning("Dwa tereny na kratce %s: %s i %s" % [cell, _painted[cell], terrain])
	_painted[cell] = terrain
	ground.set_cell(cell, source, tile)  # także pod przeszkodą: w walce ArenaCover nie wycina wtedy dziury w terenie
	if WALKABLE.has(terrain):
		return
	obstacles.set_cell(cell, source, tile)
	_blocked[cell] = true
	_solid[cell] = true


func _patterns(terrain: String) -> WangPatterns:
	return load(PATTERNS % terrain)


static func _shifted_up(cells: Dictionary) -> Dictionary:
	var result := {}
	for v: Vector2i in cells:
		result[v + Vector2i.UP] = true
	return result
