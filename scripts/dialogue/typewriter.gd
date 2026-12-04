class_name Typewriter
extends RefCounted
## Efekt maszyny do pisania: ile znaków tekstu jest już widać.
## Sama logika (bez węzłów), widok tylko odczytuje visible_characters().

const DEFAULT_SPEED := 40.0  # znaków na sekundę

var chars_per_second: float
var total := 0

var _progress := 0.0


func _init(speed := DEFAULT_SPEED) -> void:
	assert(speed > 0.0, "Prędkość pisania musi być dodatnia")
	chars_per_second = speed


## Zaczyna pisać nowy tekst o podanej długości.
func reset(total_chars: int) -> void:
	total = maxi(total_chars, 0)
	_progress = 0.0


func update(delta: float) -> void:
	_progress = minf(_progress + delta * chars_per_second, total)


## Pokazuje od razu cały tekst (gracz pospieszył).
func finish() -> void:
	_progress = total


func visible_characters() -> int:
	return int(_progress)


func is_done() -> bool:
	return visible_characters() >= total
