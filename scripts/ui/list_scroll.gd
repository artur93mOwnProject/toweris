class_name ListScroll
extends RefCounted
## Przewijanie długiej listy w okienku bez sceny (do testów): okno pokazuje `visible` wierszy od `top`
## i przesuwa się tylko wtedy, gdy kursor z niego wychodzi (także przy przeskoku z końca na początek).

var top := 0  ## pierwszy widoczny wiersz
var visible := 1  ## ile wierszy mieści okienko


func _init(rows_visible := 1) -> void:
	visible = maxi(rows_visible, 1)


## Przesuwa okno tak, żeby wiersz `index` listy o `count` wierszach był widoczny.
func follow(index: int, count: int) -> void:
	if index < top:
		top = index
	elif index >= top + visible:
		top = index - visible + 1
	top = clampi(top, 0, maxi(count - visible, 0))


## Ile wierszy listy o `count` wierszach widać naraz.
func shown(count: int) -> int:
	return mini(count, visible)


func more_above() -> bool:
	return top > 0


func more_below(count: int) -> bool:
	return top + visible < count
