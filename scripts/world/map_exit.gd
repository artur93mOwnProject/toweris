class_name MapExit
extends Node2D
## Przejście na inną mapę: wejście na kratki `area` przenosi bohatera na `target_map`
## (krawędź mapy, drzwi domu, wejście do drzewa). Węzeł stoi na lewej górnej kratce obszaru.
## Zamknięte przejście blokuje ruch; przy próbie wejścia bohater wypowiada `locked_dialogue`
## (np. „Najpierw drewno dla mamy”). Zamknięte jest, gdy nie ma celu, gdy czeka na flagę
## fabularną `open_flag` albo (bez `open_flag`) gdy ma ustawiony `locked_dialogue`.

@export_file("*.tscn") var target_map := ""
@export var spawn_cell := Vector2i.ZERO  ## gdzie bohater pojawia się na mapie docelowej
@export var spawn_facing := Vector2i.DOWN  ## w którą stronę wtedy patrzy
@export var area := Rect2i(0, 0, 1, 1)  ## kratki przejścia względem kratki węzła
@export var locked_dialogue: Dialogue  ## powód zamknięcia; bez `open_flag` = zamknięte na stałe
@export var open_flag := ""  ## niepusta = zamknięte, dopóki ta flaga fabularna nie jest ustawiona
@export var is_ending := false  ## koniec dema: `target_map` to scena końcowa, a gra zapisuje się na tej mapie, na `spawn_cell`
@export_group("Schody")
## Kroki po stopniach po wejściu na przejście (bohater znika w głębi schodów), np. [RIGHT, DOWN, DOWN].
@export var walk_in: Array[Vector2i] = []
## Kroki na mapie docelowej z drugiego końca schodów do `spawn_cell` (bohater wyłania się ze schodów).
@export var arrival_walk: Array[Vector2i] = []
## Wysokość bohatera nad podłogą (px) na starcie i po każdym kroku `walk_in` (StairWalk.lifts); pusta = płasko.
@export var walk_in_lift: Array[int] = []
## To samo dla `arrival_walk` na mapie docelowej.
@export var arrival_lift: Array[int] = []

var cell := Vector2i.ZERO
## Sprawdzanie flag fabularnych (flaga: String) -> bool; w grze Game.has_flag, w testach podmiana.
var has_flag: Callable = func(_flag: String) -> bool: return false


func _ready() -> void:
	add_to_group("map_exits")
	add_to_group("blockers")
	cell = Grid.to_cell(global_position)
	has_flag = Game.has_flag


func is_locked() -> bool:
	return is_closed(target_map, open_flag, locked_dialogue != null, has_flag)


## Reguła zamknięcia przejścia (wspólna ze spisem map MapInfo).
static func is_closed(target: String, flag: String, has_locked_dialogue: bool, check: Callable) -> bool:
	if target.is_empty():
		return true
	if not flag.is_empty():
		return not check.call(flag)
	return has_locked_dialogue


func contains(c: Vector2i) -> bool:
	return Grid.covers(cell, area, c)


## Zamknięte przejście blokuje ruch jak ściana; otwarte można przejść.
func blocks(c: Vector2i) -> bool:
	return is_locked() and contains(c)
