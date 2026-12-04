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
