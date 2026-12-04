class_name RoomBuilder
extends RefCounted
## Buduje wnętrza (pokoje) na warstwach MapBuildera: podłoga z powtarzanego wzoru, rama ścian
## z przerwą na drzwi, ściany działowe między pokojami i meble z kafelków (meble i ściany są
## w warstwie Obstacles, więc blokują ruch). Ozdoby, na które można wejść (dywan, schody), idą do Decor.
## Kafelki ze scenes/world/interior_tileset.tres (tools/maps/build_interior_tileset.gd).

const TILESET_PATH := "res://scenes/world/interior_tileset.tres"
const FLOOR := 0  # TilesetInteriorFloor.png
const WALL := 1  # TilesetWallSimple.png
const ELEMENT := 2  # TilesetElement.png
const BED := 3  # TilesetBed.png

## Rama ścian 5×5 w TilesetWallSimple: rogi w narożnikach, krawędź z kafelka obok rogu.
const FRAME_LAST := 4

var _map: MapBuilder


func _init(map: MapBuilder) -> void:
	_map = map


## Podłoga w prostokącie `rect`, wzór `pattern` (prostokąt w atlasie podłóg) powtarzany w kółko.
func floor_tiles(rect: Rect2i, pattern: Rect2i) -> void:
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			var offset := Vector2i(posmod(x - rect.position.x, pattern.size.x), posmod(y - rect.position.y, pattern.size.y))
			_map.ground.set_cell(Vector2i(x, y), FLOOR, pattern.position + offset)


## Rama ścian po obwodzie `rect` (ściany należą do `rect`); `frame_origin` = lewy górny róg ramy 5×5
## w atlasie ścian; `openings` = kratki obwodu bez ściany (drzwi).
func walls(rect: Rect2i, frame_origin: Vector2i, openings: Array[Vector2i] = []) -> void:
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			var c := Vector2i(x, y)
			var frame := frame_tile(rect, c)
			if frame != Vector2i(-1, -1) and not openings.has(c):
				_map.obstacles.set_cell(c, WALL, frame_origin + frame)


## Kafelek ramy 5×5 dla kratki `c` na obwodzie `rect`: (0|1|4, 0|1|4); (-1, -1) = wnętrze pokoju.
static func frame_tile(rect: Rect2i, c: Vector2i) -> Vector2i:
	var col := 0 if c.x == rect.position.x else (FRAME_LAST if c.x == rect.end.x - 1 else 1)
	var row := 0 if c.y == rect.position.y else (FRAME_LAST if c.y == rect.end.y - 1 else 1)
	if col == 1 and row == 1:
		return Vector2i(-1, -1)
	return Vector2i(col, row)


## Ściana działowa od `from` do `to` (prosta pozioma albo pionowa, końce włącznie), bez kratek `openings`.
func wall_line(from: Vector2i, to: Vector2i, frame_origin: Vector2i, openings: Array[Vector2i] = []) -> void:
	var tile := frame_origin + (Vector2i(1, 0) if from.y == to.y else Vector2i(0, 1))
	for c in line_cells(from, to):
		if not openings.has(c):
			_map.obstacles.set_cell(c, WALL, tile)


## Kratki prostej linii poziomej albo pionowej od `from` do `to` (końce włącznie, w dowolnej kolejności).
static func line_cells(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if from.x != to.x and from.y != to.y:
		push_error("Ściana musi być pozioma albo pionowa: %s -> %s" % [from, to])
		return cells
	var step := (to - from).sign()
	var c := from
	cells.append(c)
	while c != to:
		c += step
		cells.append(c)
	return cells


## Ustawia meble z listy: każdy element to [źródło, prostokąt w atlasie, lewy górny róg na mapie].
func furnish(items: Array) -> void:
	for item: Array in items:
		furniture(item[0], item[1], item[2])


## Ozdoba, na którą można wejść (dywan, schody), w warstwie Decor.
func decoration(source: int, atlas: Rect2i, at: Vector2i) -> void:
	_paint(_map.decor, source, atlas, at)


## Mebel z kafelków: prostokąt `atlas` ze źródła `source` postawiony lewym górnym rogiem na `at`.
func furniture(source: int, atlas: Rect2i, at: Vector2i) -> void:
	_paint(_map.obstacles, source, atlas, at)


func _paint(layer: TileMapLayer, source: int, atlas: Rect2i, at: Vector2i) -> void:
	for y in atlas.size.y:
		for x in atlas.size.x:
			layer.set_cell(at + Vector2i(x, y), source, atlas.position + Vector2i(x, y))
