class_name RoomBuilder
extends RefCounted
## Buduje wnętrza (pokoje) na warstwach MapBuildera: podłoga z powtarzanego wzoru, rama ścian
## z przerwą na drzwi i meble z kafelków (meble i ściany są w warstwie Obstacles, więc blokują ruch).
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


## Mebel z kafelków: prostokąt `atlas` ze źródła `source` postawiony lewym górnym rogiem na `at`.
func furniture(source: int, atlas: Rect2i, at: Vector2i) -> void:
	for y in atlas.size.y:
		for x in atlas.size.x:
			_map.obstacles.set_cell(at + Vector2i(x, y), source, atlas.position + Vector2i(x, y))
