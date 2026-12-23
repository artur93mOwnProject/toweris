class_name PathShape
extends RefCounted
## Kształt krętej ścieżki: gładka krzywa (Catmull-Rom) przez punkty kontrolne,
## „malowana” okrągłym pędzlem o podanej szerokości. Zwraca zbiór komórek (klucze słownika).

const SAMPLES_PER_CELL := 4  # gęstość próbkowania krzywej, żeby nie było dziur


static func cells_along(points: Array[Vector2i], width: float) -> Dictionary:
	return cells_tapered(points, width, width)


## Jak cells_along, ale szerokość płynnie przechodzi od `start_width` do `end_width` (np. korzeń).
static func cells_tapered(points: Array[Vector2i], start_width: float, end_width: float) -> Dictionary:
	var cells := {}
	for i in points.size() - 1:
		var p0 := Vector2(points[maxi(i - 1, 0)])
		var p1 := Vector2(points[i])
		var p2 := Vector2(points[i + 1])
		var p3 := Vector2(points[mini(i + 2, points.size() - 1)])
		var steps := maxi(1, int(p1.distance_to(p2) * SAMPLES_PER_CELL))
		for s in steps + 1:
			var t := float(s) / steps
			var width := lerpf(start_width, end_width, (i + t) / (points.size() - 1))
			_stamp(cells, _catmull_rom(p0, p1, p2, p3, t), width / 2.0)
	return cells


static func _catmull_rom(p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, t: float) -> Vector2:
	var t2 := t * t
	var t3 := t2 * t
	return 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 \
			+ (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)


static func _stamp(cells: Dictionary, center: Vector2, radius: float) -> void:
	var r := int(ceil(radius))
	var base := Vector2i(center.round())
	for dy in range(-r, r + 1):
		for dx in range(-r, r + 1):
			var c := base + Vector2i(dx, dy)
			if Vector2(c).distance_to(center) <= radius:
				cells[c] = true
