class_name MapObject
extends Node2D
## Obiekt na mapie (dom, stos drewna, studnia…), który blokuje ruch na kratkach footprintu.
## Węzeł stoi na swojej kratce (dla domu: kratka drzwi); footprint jest względem niej.
## Grafika to dziecko „Sprite” ustawione w scenie obiektu (scenes/world/objects/).

## Blokowane kratki względem kratki obiektu, np. Rect2i(-1, -4, 4, 5) = 4 kratki szerokości, 5 w górę.
@export var footprint := Rect2i(0, 0, 1, 1)
## Kratki wewnątrz footprintu, które nie blokują (np. drzwi, przez które przechodzi MapExit).
@export var openings: Array[Vector2i] = []
## Obiekt nie znika na czas walki obok niego (np. pień Hanataki).
@export var stays_in_battle := false

var cell := Vector2i.ZERO


func _ready() -> void:
	add_to_group("blockers")
	cell = Grid.to_cell(position)
	position = Grid.to_position(cell)


func blocks(c: Vector2i) -> bool:
	return Grid.covers(cell, footprint, c) and not openings.has(c - cell)


## Wszystkie kratki zajmowane przez obiekt (np. żeby generator mapy nie sadził tam drzew).
func covered_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y in range(footprint.position.y, footprint.end.y):
		for x in range(footprint.position.x, footprint.end.x):
			cells.append(cell + Vector2i(x, y))
	return cells
