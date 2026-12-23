class_name CloudDrift
extends Node2D
## Chmury powoli płyną w lewo i w prawo o całe piksele (np. ławica, w której znika pień Hanataki).

const REACH := 6.0  ## tyle pikseli w każdą stronę
const PERIOD := 16.0  ## sekund na pełne tam i z powrotem

var _time := 0.0


func _process(delta: float) -> void:
	_time = fmod(_time + delta, PERIOD)
	position.x = offset_at(_time)


static func offset_at(time: float) -> float:
	return roundf(sin(time / PERIOD * TAU) * REACH)
