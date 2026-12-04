class_name IntroTimeline
extends RefCounted
## Czas intro bez widoku: który kadr trwa, jak daleko w nim jesteśmy, jasność (wejście i wyjście
## z czerni) oraz przechodzenie dalej i pomijanie.

signal slide_started(index: int)
signal finished

const FADE_TIME := 1.0  # sekundy wejścia z czerni i zejścia do czerni na każdym kadrze

var index := 0
var elapsed := 0.0

var _durations: Array[float] = []
var _finished := false


func start(durations: Array[float]) -> void:
	_durations = durations
	index = 0
	elapsed = 0.0
	_finished = false
	if _durations.is_empty():
		_finish()
	else:
		slide_started.emit(index)


func is_finished() -> bool:
	return _finished


func update(delta: float) -> void:
	if _finished:
		return
	elapsed += delta
	while not _finished and elapsed >= _durations[index]:
		elapsed -= _durations[index]
		_go_to(index + 1)


## Postęp bieżącego kadru od 0 do 1 (do ruchu kamery).
func progress() -> float:
	if _finished:
		return 1.0
	return clampf(elapsed / _durations[index], 0.0, 1.0)


## Jasność kadru: 0 = czerń, 1 = pełny obraz. Rośnie przez FADE_TIME na początku i maleje na końcu.
func brightness() -> float:
	if _finished:
		return 0.0
	var fade := minf(FADE_TIME, _durations[index] / 2.0)
	var into := elapsed / fade
	var out := (_durations[index] - elapsed) / fade
	return clampf(minf(into, out), 0.0, 1.0)


## Gracz nacisnął Enter: od razu następny kadr.
func next_slide() -> void:
	if not _finished:
		elapsed = 0.0
		_go_to(index + 1)


## Gracz pominął całe intro.
func skip() -> void:
	if not _finished:
		_finish()


func _go_to(new_index: int) -> void:
	if new_index >= _durations.size():
		_finish()
		return
	index = new_index
	slide_started.emit(index)


func _finish() -> void:
	_finished = true
	finished.emit()
