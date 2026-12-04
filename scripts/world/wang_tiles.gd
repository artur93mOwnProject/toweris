class_name WangTiles
extends Resource
## Kafelki przejść „Wang” z narożnikami (np. trawa ↔ ścieżka z PixelLab): każdy kafelek ma w 4 rogach
## teren górny (trawa) albo dolny (ścieżka), więc 16 kafelków pokrywa każdy kształt ścieżki.
## Ścieżkę zapisujemy jako zbiór wierzchołków siatki: kafelek na kratce (x, y) ma rogi w wierzchołkach
## (x, y), (x+1, y), (x, y+1) i (x+1, y+1). Dane (który kafelek atlasu ma które rogi) są w .tres.

const NW := 1
const NE := 2
const SW := 4
const SE := 8
const ALL_LOWER := NW | NE | SW | SE

## Maska rogów z terenem dolnym (suma NW/NE/SW/SE) → kafelek w atlasie.
@export var tiles: Dictionary[int, Vector2i] = {}


## Maska rogów kratki `cell`: które z jej 4 wierzchołków należą do terenu dolnego `lower`.
static func mask_at(cell: Vector2i, lower: Dictionary) -> int:
	var mask := 0
	if lower.has(cell):
		mask |= NW
	if lower.has(cell + Vector2i.RIGHT):
		mask |= NE
	if lower.has(cell + Vector2i.DOWN):
		mask |= SW
	if lower.has(cell + Vector2i.ONE):
		mask |= SE
	return mask


## Kafelek atlasu dla kratki `cell` przy wierzchołkach terenu dolnego `lower`.
func tile_for(cell: Vector2i, lower: Dictionary) -> Vector2i:
	return tiles[mask_at(cell, lower)]


## Czy zestaw ma kafelek dla każdej z 16 kombinacji rogów.
func is_complete() -> bool:
	for mask in ALL_LOWER + 1:
		if not tiles.has(mask):
			return false
	return true
