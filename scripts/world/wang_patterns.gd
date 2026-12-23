class_name WangPatterns
extends Resource
## Kafelki Wang dobierane po otoczeniu 4×4 wierzchołków (metadane PixelLab). Potrzebne terenom z wysoką
## ścianą (korzenie, las, klify): ten sam układ 4 rogów ma tam różne kafelki zależnie od tego, co jest
## rząd wyżej i niżej. Środkowe 2×2 wzorca to rogi kratki. Teren opisuje zbiór wierzchołków „wysokich”.

const LOW := 0  ## np. trawa
const HIGH := 1  ## np. wierzch korzenia
const WALL := 2  ## ściana: wierzchołek tuż pod wysokim
const ANY := 255
const SIDE := 4
const NONE := Vector2i(-1, -1)

## Wzorce po 16 liczb (rzędami), od najbardziej szczegółowych; `atlas` ma kafelek dla każdego wzorca.
@export var patterns: Array[PackedInt32Array] = []
@export var atlas: Array[Vector2i] = []
## Czy zestaw ma wysoką ścianę (wzorce z WALL).
@export var tall := false
## Ile rzędów wierzchołków pod wysokim terenem zajmuje ściana.
@export var wall_rows := 1
## Zbiór wierzchołków opisuje teren niski (np. morze, śnieg), a reszta jest wysoka (trawa).
@export var describes_low := false


## Rodzaj terenu w wierzchołku `v` dla zbioru wierzchołków `cells`.
func terrain_at(v: Vector2i, cells: Dictionary) -> int:
	if describes_low:
		return LOW if cells.has(v) else HIGH
	if cells.has(v):
		return HIGH
	if tall:
		for row in range(1, wall_rows + 1):
			if cells.has(v + Vector2i.UP * row):
				return WALL
	return LOW


## Kafelek atlasu dla kratki `cell`; NONE, gdy zestaw nie ma takiego kształtu.
func tile_for(cell: Vector2i, cells: Dictionary) -> Vector2i:
	var around := PackedInt32Array()
	for y in SIDE:
		for x in SIDE:
			around.append(terrain_at(cell + Vector2i(x - 1, y - 1), cells))
	for i in patterns.size():
		if _matches(patterns[i], around):
			return atlas[i]
	return NONE


## Czy na kratce jest choć kawałek opisywanego terenu (albo jego ściany), a nie sama trawa wokół.
func covers(cell: Vector2i, cells: Dictionary) -> bool:
	var around := HIGH if describes_low else LOW
	for d: Vector2i in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ONE]:
		if terrain_at(cell + d, cells) != around:
			return true
	return false


static func _matches(pattern: PackedInt32Array, around: PackedInt32Array) -> bool:
	for i in pattern.size():
		if pattern[i] != ANY and pattern[i] != around[i]:
			return false
	return true
