class_name StairHint
extends Sprite2D
## Strzałka na wejściu na schody: pokazuje, gdzie wejść i w którą stronę iść (MapBuilder.add_stairs).
## Grafika strzałki wskazuje w prawo, `direction` ją obraca; kołysze się o całe piksele (ArrowBob).

@export var direction := Vector2i.RIGHT

var _time := 0.0


func _ready() -> void:
	rotation = Vector2(direction).angle()


func _process(delta: float) -> void:
	_time += delta
	var shift := Vector2(ArrowBob.offset(_time, direction))
	offset = shift.rotated(-rotation).round()  # offset jest w układzie obróconej strzałki
