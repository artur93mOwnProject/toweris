class_name WalkCycle
extends RefCounted
## Która klatka animacji chodu pokazać w trakcie kroku. Pełny cykl chodu to dwa kroki (lewa i prawa
## noga), więc każdy krok gra połowę klatek, a kolejne kroki zmieniają połowy. Gdy bohater stanie,
## cykl zaczyna się od początku.

var frame_count: int

var _step := 0


func _init(frames: int) -> void:
	frame_count = frames


## Klatka dla postępu bieżącego kroku (0.0 = początek, 1.0 = koniec).
func frame_at(progress: float) -> int:
	var half := maxi(frame_count / 2, 1)
	var in_half := mini(int(clampf(progress, 0.0, 1.0) * half), half - 1)
	return ((_step % 2) * half + in_half) % frame_count


## Krok skończony, a bohater idzie dalej: następny krok gra drugą połowę cyklu.
func next_step() -> void:
	_step += 1


## Bohater stanął: następny chód zaczyna się od pierwszej klatki.
func reset() -> void:
	_step = 0
