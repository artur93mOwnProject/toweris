class_name MapExit
extends Node2D
## Przejście na inną mapę: wejście na kratki `area` przenosi bohatera na `target_map`
## (krawędź mapy, drzwi domu, wejście do drzewa). Węzeł stoi na lewej górnej kratce obszaru.
## Zamknięte przejście (bez celu albo z `locked_dialogue`) blokuje ruch; przy próbie wejścia
## bohater wypowiada `locked_dialogue` (np. „Najpierw drewno dla mamy”).

@export_file("*.tscn") var target_map := ""
@export var spawn_cell := Vector2i.ZERO  ## gdzie bohater pojawia się na mapie docelowej
@export var spawn_facing := Vector2i.DOWN  ## w którą stronę wtedy patrzy
@export var area := Rect2i(0, 0, 1, 1)  ## kratki przejścia względem kratki węzła
@export var locked_dialogue: Dialogue  ## ustawione = przejście zamknięte (powód w dialogu)

var cell := Vector2i.ZERO


func _ready() -> void:
	add_to_group("map_exits")
	add_to_group("blockers")
	cell = Grid.to_cell(global_position)


func is_locked() -> bool:
	return target_map.is_empty() or locked_dialogue != null


func contains(c: Vector2i) -> bool:
	return Grid.covers(cell, area, c)


## Zamknięte przejście blokuje ruch jak ściana; otwarte można przejść.
func blocks(c: Vector2i) -> bool:
	return is_locked() and contains(c)
