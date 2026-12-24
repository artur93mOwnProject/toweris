class_name StrollPlan
extends RefCounted
## Dokąd idzie mieszkaniec: chodzi między przystankami (kratki mapy), a gdy ktoś stanie mu na drodze,
## czeka chwilę i zawraca do innego przystanku. Dzięki temu nigdy nie zamyka bohatera w wąskim miejscu.
## Same obliczenia, bez węzłów (testy w tests/world/test_stroll_plan.gd).

const PATIENCE := 3  ## tyle prób przejścia, zanim mieszkaniec wybierze inny przystanek
const DIRECTIONS: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]

var stops: Array[Vector2i]
var stop := 0  ## przystanek, do którego teraz idzie (albo na którym stoi)

var _path: Array[Vector2i] = []
var _waits := 0


func _init(route: Array[Vector2i]) -> void:
	stops = route


func walks() -> bool:
	return stops.size() > 1


## Kierunek następnego kroku z kratki `cell`; ZERO = stoi (doszedł albo czeka, aż zwolni się droga).
## `can_walk`: (cell) -> bool, stałe przeszkody; `is_free`: (cell) -> bool, czy nikt tam teraz nie stoi.
func next_step(cell: Vector2i, can_walk: Callable, is_free: Callable) -> Vector2i:
	if not walks() or cell == stops[stop]:
		return Vector2i.ZERO
	if _path.is_empty():
		_path = find_path(cell, stops[stop], can_walk)
		if _path.is_empty():
			choose_next()
			return Vector2i.ZERO
	if not is_free.call(_path[0]):
		_waits += 1
		if _waits >= PATIENCE:
			choose_next()
		return Vector2i.ZERO
	_waits = 0
	return _path.pop_front() - cell


func has_arrived(cell: Vector2i) -> bool:
	return walks() and cell == stops[stop]


## Następny przystanek po kolei (po ostatnim znowu pierwszy).
func choose_next() -> void:
	stop = (stop + 1) % stops.size()
	_path = []
	_waits = 0


## Najkrótsza droga po kratkach (bez kratki startu, z celem); pusta, gdy nie ma przejścia.
static func find_path(from: Vector2i, to: Vector2i, can_walk: Callable) -> Array[Vector2i]:
	var came := {from: from}
	var queue: Array[Vector2i] = [from]
	var head := 0
	while head < queue.size() and not came.has(to):
		var cell := queue[head]
		head += 1
		for direction in DIRECTIONS:
			var next := cell + direction
			if not came.has(next) and can_walk.call(next):
				came[next] = cell
				queue.append(next)
	var path: Array[Vector2i] = []
	if not came.has(to):
		return path
	var step := to
	while step != from:
		path.push_front(step)
		step = came[step]
	return path
