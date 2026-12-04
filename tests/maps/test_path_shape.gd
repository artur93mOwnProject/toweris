extends TestCase
## Testy krętych ścieżek.


func test_path_passes_through_all_points() -> void:
	var points: Array[Vector2i] = [Vector2i(0, 0), Vector2i(8, 3), Vector2i(12, 10)]
	var cells := PathShape.cells_along(points, 3.0)
	for p in points:
		assert_true(cells.has(p), "ścieżka omija punkt %s" % p)


func test_path_is_connected() -> void:
	var points: Array[Vector2i] = [Vector2i(0, 0), Vector2i(10, 4), Vector2i(3, 12)]
	var cells := PathShape.cells_along(points, 2.5)
	assert_eq(_reachable(Vector2i(0, 0), cells), cells.size(), "ścieżka ma dziury")


func test_width_controls_thickness() -> void:
	var points: Array[Vector2i] = [Vector2i(0, 0), Vector2i(10, 0)]
	var thin := PathShape.cells_along(points, 1.0)
	var wide := PathShape.cells_along(points, 3.0)
	assert_true(wide.size() > thin.size() * 2, "szersza ścieżka powinna mieć więcej kratek")
	assert_true(wide.has(Vector2i(5, 1)) and wide.has(Vector2i(5, -1)))


func _reachable(start: Vector2i, cells: Dictionary) -> int:
	var seen := {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var c: Vector2i = queue.pop_back()
		for d: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if cells.has(c + d) and not seen.has(c + d):
				seen[c + d] = true
				queue.append(c + d)
	return seen.size()
