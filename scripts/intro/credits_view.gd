class_name CreditsView
extends Node2D
## Napisy końcowe na czarnym ekranie. Trzymany Enter przyspiesza, Esc pomija; po końcu sygnał `finished`.

signal finished

const VIEW := Vector2(480, 270)
const SECTION_GAP := 22.0

var _roll: CreditsRoll
var _text := Node2D.new()


func play(credits: Credits) -> void:
	add_child(_text)
	_roll = CreditsRoll.new(VIEW.y, _build(credits))
	_roll.finished.connect(finished.emit)
	_text.position.y = _roll.top()


func _process(delta: float) -> void:
	if _roll and not _roll.is_finished():
		_roll.update(delta, Input.is_action_pressed("ui_accept"))
		_text.position.y = _roll.top()


func _unhandled_input(event: InputEvent) -> void:
	if _roll and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_roll.skip()


## Układa linie od góry; zwraca wysokość całego tekstu.
func _build(credits: Credits) -> float:
	var y := 0.0
	for section in credits.sections:
		y = _add_line(section.heading, UiStyle.COLOR_HIGHLIGHT, y)
		for line in section.lines:
			y = _add_line(line, UiStyle.COLOR_TEXT, y)
		y += SECTION_GAP
	return y


func _add_line(text: String, color: Color, y: float) -> float:
	var label := UiStyle.make_label(tr(text), color)
	label.position = Vector2(0, y)
	label.size = Vector2(VIEW.x, UiStyle.LINE_HEIGHT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.add_child(label)
	return y + UiStyle.LINE_HEIGHT
