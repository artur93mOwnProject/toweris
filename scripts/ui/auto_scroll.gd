class_name AutoScroll
extends RefCounted
## Samoczynne przewijanie tekstu dłuższego niż okienko, bez sceny (do testów): postój na początku,
## powolny przesuw do końca, postój i powrót na początek. Przesunięcie to całe piksele.

const HOLD_TOP := 2.0  ## sekundy na przeczytanie początku
const HOLD_BOTTOM := 2.5
const SPEED := 12.0  ## piksele na sekundę


## O ile pikseli przesunąć tekst po `time` sekundach, gdy poza okienkiem jest `overflow` pikseli.
static func offset_at(time: float, overflow: float) -> int:
	if overflow <= 0.0:
		return 0
	var moving := overflow / SPEED
	var moment := fmod(time, HOLD_TOP + moving + HOLD_BOTTOM)
	return floori(clampf((moment - HOLD_TOP) * SPEED, 0.0, overflow))
