class_name MenuCursor
extends RefCounted
## Kursor w pionowej liście menu: przesuwanie w górę i w dół z zawijaniem (z ostatniej pozycji
## na pierwszą i odwrotnie). Wspólny dla wszystkich menu (ekwipunek, później przedmioty, sklep).

var index := 0
var count := 0:
	set(value):
		count = maxi(value, 0)
		index = clampi(index, 0, maxi(count - 1, 0))


func move(delta: int) -> void:
	if count > 0:
		index = posmod(index + delta, count)


## Krok kursora z naciśniętego klawisza: w górę albo w lewo -1, w dół albo w prawo +1, inny klawisz 0.
static func step_from(event: InputEvent) -> int:
	if _any_pressed(event, ["move_up", "ui_up", "move_left", "ui_left"]):
		return -1
	if _any_pressed(event, ["move_down", "ui_down", "move_right", "ui_right"]):
		return 1
	return 0


static func _any_pressed(event: InputEvent, actions: Array[String]) -> bool:
	return actions.any(func(a: String) -> bool: return event.is_action_pressed(a))
