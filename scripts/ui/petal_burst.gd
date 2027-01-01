class_name PetalBurst
extends Node2D
## Krótki wybuch płatków w menu (awans rangi, zakup): kilkanaście kwadracików leci na boki, opada i znika.

const COUNT := 18
const LIFE := 0.8
const GRAVITY := 120.0

var _color: Color
var _time := 0.0
var _speeds: Array[Vector2] = []


func _init(at: Vector2, color: Color) -> void:
	position = at
	_color = color
	for i in COUNT:
		_speeds.append(Vector2.UP.rotated(TAU * i / COUNT + randf_range(-0.2, 0.2)) * randf_range(40.0, 95.0))


func _process(delta: float) -> void:
	_time += delta
	if _time > LIFE:
		queue_free()
	queue_redraw()


func _draw() -> void:
	for i in COUNT:
		var at := _speeds[i] * _time + Vector2(0, GRAVITY * _time * _time)
		var side := 4 if _time < LIFE * 0.5 else 2
		draw_rect(Rect2(at.round(), Vector2(side, side)).grow(1), UiStyle.COLOR_OUTLINE)
		draw_rect(Rect2(at.round(), Vector2(side, side)), _color.lightened(0.15 * (i % 4)))
