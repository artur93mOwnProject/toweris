class_name PetalShape
extends RefCounted
## Kształt płatka rysowanego w kodzie (kwiat umiejętności, scena nauki): zaokrąglony, najszerszy za połową,
## z ostrym czubkiem. Cieniowanie to kilka mniejszych płatków jeden w drugim i żyłka, bez rozmycia.

const STEPS := 14
const WIDEST := 0.75  ## im mniej, tym bliżej środka kwiatu płatek jest najszerszy


## Obrys płatka od `start` do `tip` pikseli od `center` w kierunku `dir`, szeroki najwyżej na `half_width` w każdą stronę.
static func points(center: Vector2, dir: Vector2, start: float, tip: float, half_width: float) -> PackedVector2Array:
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	var across := dir.orthogonal()
	for i in STEPS + 1:
		var t := float(i) / STEPS
		var along := center + dir * lerpf(start, tip, t)
		var wide := across * half_width * sin(PI * pow(t, WIDEST))
		left.append((along + wide).round())
		right.append((along - wide).round())
	right.reverse()
	left.append_array(right.slice(1, -1))
	return left


## Płatek w kolorze `color`: ciemny brzeg, trzy tony do środka i żyłka.
static func paint(item: CanvasItem, center: Vector2, dir: Vector2, start: float, tip: float, half_width: float, color: Color) -> void:
	if tip - start < 6.0 or half_width < 4.0:
		return
	_fill(item, points(center, dir, start - 1.0, tip + 2.0, half_width + 2.0), color.darkened(0.6))
	_fill(item, points(center, dir, start, tip, half_width), color.darkened(0.12))
	_fill(item, points(center, dir, start + 2.0, tip - 7.0, half_width * 0.76), color.lightened(0.14))
	_fill(item, points(center, dir, start + 2.0, tip - 20.0, half_width * 0.42), color.lightened(0.34))
	item.draw_line((center + dir * (start + 4.0)).round(), (center + dir * (tip - 9.0)).round(), color.darkened(0.18), 1.0)


static func _fill(item: CanvasItem, shape: PackedVector2Array, color: Color) -> void:
	if not Geometry2D.triangulate_polygon(shape).is_empty():
		item.draw_colored_polygon(shape, color)
