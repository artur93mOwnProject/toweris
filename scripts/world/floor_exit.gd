class_name FloorExit
extends Node2D
## Wyjście z piętra (np. wejście do wielkiego drzewa). Węzeł stoi na kratce wejścia:
## bohater, który na nią wejdzie, przechodzi na kolejne piętro.
## Reszta obiektu (footprint nad wejściem i po bokach) blokuje ruch.

@export_file("*.tscn") var target_floor := ""
@export var spawn_cell := Vector2i.ZERO  # gdzie bohater pojawia się na nowym piętrze
@export var footprint := Vector2i(5, 5)  # szerokość (nieparzysta) × wysokość w kratkach, wejście w środku dolnego rzędu

var cell := Vector2i.ZERO


func _ready() -> void:
	add_to_group("blockers")
	add_to_group("floor_exits")
	cell = Grid.to_cell(position)
	position = Grid.to_position(cell)


func blocks(c: Vector2i) -> bool:
	if c == cell:
		return false
	return Grid.covers(cell, Grid.centered_footprint(footprint), c)
