class_name FleeHint
extends Control
## Podpowiedź ucieczki w lewym dolnym rogu walki: napis „Hold Q+E: Flee” i kółko, które wypełnia się
## podczas trzymania (FleeHold). Gdy z walki nie da się uciec, wszystko jest szare.

const SPOT := Vector2(8, 250)  ## lewy górny róg podpowiedzi na ekranie
const RING_RADIUS := 5.0
const RING_WIDTH := 2.0
const RING_POINTS := 24
const COLOR_FILL := Color("ffd76a")  ## złoto jak obrys wybranego płatka
const COLOR_EMPTY := Color(1, 1, 1, 0.3)

var progress := 0.0:
	set(value):
		progress = value
		queue_redraw()
var blocked := false:
	set(value):
		blocked = value
		_label.modulate = UiStyle.COLOR_DISABLED if value else Color.WHITE
		queue_redraw()

var _label: Label


func _init() -> void:
	position = SPOT
	_label = UiStyle.make_label("", UiStyle.COLOR_TEXT)
	UiStyle.add_outline(_label)
	_label.position = Vector2(RING_RADIUS * 2 + 4, -4)
	add_child(_label)


func _ready() -> void:
	Controls.device_changed.connect(_refresh_text)
	_refresh_text()


func _refresh_text() -> void:
	_label.text = ControlNames.fill(tr("BATTLE_FLEE_HINT"))


func _draw() -> void:
	var center := Vector2(RING_RADIUS, RING_RADIUS)
	draw_arc(center, RING_RADIUS, 0, TAU, RING_POINTS, UiStyle.COLOR_OUTLINE, RING_WIDTH + 2)
	draw_arc(center, RING_RADIUS, 0, TAU, RING_POINTS, COLOR_EMPTY, RING_WIDTH)
	if progress > 0.0 and not blocked:
		draw_arc(center, RING_RADIUS, -PI / 2, -PI / 2 + TAU * progress, RING_POINTS, COLOR_FILL, RING_WIDTH)
