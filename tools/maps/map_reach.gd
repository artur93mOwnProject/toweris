class_name MapReach
extends RefCounted
## Dokąd bohater dojdzie na mapie (wypełnianie od kratki startu po 4 kierunkach).
## Służy do wykrywania dziur w brzegu mapy: bohater ma dojść do krawędzi tylko przez przejścia.

const DIRECTIONS: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]


## Kratki osiągalne ze `start` w granicach `bounds`; `walkable(c) -> bool` mówi, czy na kratkę da się wejść.
static func reachable(start: Vector2i, bounds: Rect2i, walkable: Callable) -> Dictionary:
	var seen := {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var c: Vector2i = queue.pop_back()
		for d in DIRECTIONS:
			var n := c + d
			if bounds.has_point(n) and not seen.has(n) and walkable.call(n):
				seen[n] = true
				queue.append(n)
	return seen


## Dziury w brzegu: osiągalne kratki na krawędzi `bounds`, które nie są przejściem (`is_exit(c) -> bool`).
static func edge_leaks(start: Vector2i, bounds: Rect2i, walkable: Callable, is_exit: Callable) -> Array[Vector2i]:
	var leaks: Array[Vector2i] = []
	for c: Vector2i in reachable(start, bounds, walkable):
		var on_edge := c.x == bounds.position.x or c.y == bounds.position.y \
				or c.x == bounds.end.x - 1 or c.y == bounds.end.y - 1
		if on_edge and not is_exit.call(c):
			leaks.append(c)
	leaks.sort()
	return leaks
