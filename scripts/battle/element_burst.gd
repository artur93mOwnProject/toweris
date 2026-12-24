class_name ElementBurst
extends Node2D
## Iskry żywiołu po trafieniu w walce: kwadraciki w kolorze żywiołu lecą w górę i na boki i gasną
## (mniejsze, ciemniejsze). Tylko całe piksele; znika samo po LIFE sekundach.

const COUNT := 28
const LIFE := 0.7
const SPREAD := 26.0  ## najdalej w bok (piksele)
const RISE := Vector2(14, 44)  ## najmniej i najwięcej w górę (piksele)
const DARKER := 0.45  ## o tyle ciemnieje gasnąca iskra

var _color: Color
var _light: Color
var _goals: Array[Vector2] = []
var _age := 0.0


func _init(element: Element.Kind) -> void:
	_color = Element.COLORS.get(element, Color.WHITE)
	_light = _color.lerp(Color.WHITE, 0.5)
	for i in COUNT:
		_goals.append(Vector2(randf_range(-SPREAD, SPREAD), -randf_range(RISE.x, RISE.y)))


func _process(delta: float) -> void:
	_age += delta
	if _age >= LIFE:
		queue_free()
	queue_redraw()


## Miejsce iskry lecącej do `goal` w chwili `part` (0–1): szybko na boki, w górę równo, całe piksele.
static func spark_position(goal: Vector2, part: float) -> Vector2:
	return Vector2(goal.x * (1.0 - (1.0 - part) * (1.0 - part)), goal.y * part).round()


func _draw() -> void:
	var part := clampf(_age / LIFE, 0.0, 1.0)
	for i in _goals.size():
		var fade := clampf(part + float(i % 4) * 0.1, 0.0, 1.0)  # nie wszystkie gasną naraz
		if fade >= 1.0:
			continue
		var side := 3.0 if fade < 0.35 else (2.0 if fade < 0.7 else 1.0)
		var color := _light if fade < 0.35 else (_color if fade < 0.7 else _color.darkened(DARKER))
		draw_rect(Rect2(spark_position(_goals[i], part), Vector2(side, side)), color)
