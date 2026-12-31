class_name PlateCircuit
extends RefCounted
## Zasada płyt korzeniowych: zapora słucha wszystkich płyt o tym samym `circuit`. Zwykła jest otwarta, dopóki ktoś stoi
## na którejkolwiek; zapora dla dwojga (`needs_all`) czeka, aż na każdej płycie ktoś stanie, i otwiera się na stałe.


## `plates`: kratki płyt, `standing`: kratki, na których ktoś stoi.
static func is_open(plates: Array[Vector2i], standing: Array[Vector2i], needs_all: bool) -> bool:
	var is_pressed := func(plate: Vector2i) -> bool: return standing.has(plate)
	return not plates.is_empty() and (plates.all(is_pressed) if needs_all else plates.any(is_pressed))
