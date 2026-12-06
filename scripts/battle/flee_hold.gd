class_name FleeHold
extends RefCounted
## Ucieczka przez przytrzymanie dwóch przycisków (bez sceny, do testów): postęp rośnie, dopóki oba są
## wciśnięte, i spada do zera po puszczeniu; po TIME sekundach trzymania ucieczka rusza.

const TIME := 1.0  ## tyle sekund trzeba trzymać

var progress := 0.0  ## 0–1


## Kolejna klatka: `held` = oba przyciski wciśnięte; zwraca true w chwili, gdy postęp dojdzie do końca.
func update(held: bool, delta: float) -> bool:
	if not held:
		progress = 0.0
		return false
	var was_done := progress >= 1.0
	progress = minf(progress + delta / TIME, 1.0)
	return progress >= 1.0 and not was_done


func reset() -> void:
	progress = 0.0
