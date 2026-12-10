class_name MenuTabs
extends RefCounted
## Która zakładka menu jest otwarta (bez węzłów): Q i E chodzą po zakładkach z zawijaniem, M prowadzi
## na mapę, a naciśnięte na mapie zamyka menu.

enum Tab { HERO, EQUIPMENT, FLOWER, BAG, MAP, SYSTEM }

var current: Tab


func _init(start := Tab.HERO) -> void:
	current = start


## Sąsiednia zakładka: -1 w lewo (Q), +1 w prawo (E).
func step(delta: int) -> void:
	current = posmod(current + delta, Tab.size()) as Tab


## Klawisz M: przechodzi na mapę. Zwraca false, gdy mapa już była otwarta, czyli menu ma się zamknąć.
func press_map() -> bool:
	if current == Tab.MAP:
		return false
	current = Tab.MAP
	return true
