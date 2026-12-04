extends TestCase
## Testy zasięgu bohatera na mapie i dziur w brzegu.

const BOUNDS := Rect2i(0, 0, 5, 5)

var walls := {}


func before_each() -> void:
	walls = {}
	# mur dookoła mapy 5×5, w środku wolne 3×3
	for i in 5:
		for c: Vector2i in [Vector2i(i, 0), Vector2i(i, 4), Vector2i(0, i), Vector2i(4, i)]:
			walls[c] = true


func _walkable(c: Vector2i) -> bool:
	return not walls.has(c)


func _no_exit(_c: Vector2i) -> bool:
	return false


func test_closed_border_has_no_leaks() -> void:
	assert_eq(MapReach.reachable(Vector2i(2, 2), BOUNDS, _walkable).size(), 9, "tylko środek 3×3")
	assert_eq(MapReach.edge_leaks(Vector2i(2, 2), BOUNDS, _walkable, _no_exit).size(), 0)


func test_gap_in_border_is_a_leak() -> void:
	walls.erase(Vector2i(2, 0))
	assert_eq(MapReach.edge_leaks(Vector2i(2, 2), BOUNDS, _walkable, _no_exit), [Vector2i(2, 0)] as Array[Vector2i])


func test_gap_marked_as_exit_is_fine() -> void:
	walls.erase(Vector2i(2, 0))
	var is_exit := func(c: Vector2i) -> bool: return c == Vector2i(2, 0)
	assert_eq(MapReach.edge_leaks(Vector2i(2, 2), BOUNDS, _walkable, is_exit).size(), 0)
