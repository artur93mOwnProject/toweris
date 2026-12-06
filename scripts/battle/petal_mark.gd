class_name PetalMark
extends Control
## Mały listek w kolorze płatka (Petal.COLORS) przed umiejętnością na liście walki: pokazuje, z którego
## płatka kwiatu umiejętność pochodzi. Rysowany w kodzie, całe piksele, ciemny obrys jak napisy.

const SIZE := Vector2(7, 9)
## Listek czubkiem do góry, w pikselach (obrys o 1 px większy).
const LEAF := [Vector2(3.5, 0), Vector2(7, 4), Vector2(3.5, 9), Vector2(0, 4)]
const FILL := [Vector2(3.5, 1), Vector2(6, 4), Vector2(3.5, 8), Vector2(1, 4)]

var petal := Petal.Kind.BLADE:
	set(value):
		petal = value
		queue_redraw()


func _init() -> void:
	custom_minimum_size = SIZE
	size = SIZE


func _draw() -> void:
	draw_colored_polygon(PackedVector2Array(LEAF), UiStyle.COLOR_OUTLINE)
	draw_colored_polygon(PackedVector2Array(FILL), Petal.COLORS[petal])
