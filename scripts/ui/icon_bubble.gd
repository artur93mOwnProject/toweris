class_name IconBubble
extends Node2D
## Znak w małym dymku (nad postacią na mapie i nad potworem w walce). Początek układu to czubek ogonka.
## Kolor ramki mówi, jak ważny jest znak: DANGER podskakuje, reszta stoi spokojnie.

enum Frame { CALM, DANGER, BROKEN, GUARD }

const FRAMES := {
	Frame.CALM: preload("res://assets/ui/bubble/calm.png"),
	Frame.DANGER: preload("res://assets/ui/bubble/danger.png"),
	Frame.BROKEN: preload("res://assets/ui/bubble/broken.png"),
	Frame.GUARD: preload("res://assets/ui/bubble/guard.png"),
}
const SIZE := Vector2(15, 17)  ## z ogonkiem
const ICON_AT := Vector2(3, 3)  ## znak 9×9 w środku ramki

var hops := false  ## podskakuje także bez ramki DANGER
var _frame := Frame.CALM
var _icon: Texture2D
var _time := 0.0
var _lift := 0


func show_icon(frame: Frame, icon: Texture2D) -> void:
	if frame == _frame and icon == _icon:
		return
	_frame = frame
	_icon = icon
	queue_redraw()


func frame() -> Frame:
	return _frame


func icon() -> Texture2D:
	return _icon


func _process(delta: float) -> void:
	_time += delta
	var lift := ArrowBob.offset(_time, Vector2i.UP).y if hops or _frame == Frame.DANGER else 0
	if lift != _lift:
		_lift = lift
		queue_redraw()


func _draw() -> void:
	if _icon == null:
		return
	var corner := Vector2(-floorf(SIZE.x / 2.0), _lift - SIZE.y)
	draw_texture(FRAMES[_frame], corner)
	draw_texture(_icon, corner + ICON_AT)
