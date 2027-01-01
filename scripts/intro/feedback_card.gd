class_name FeedbackCard
extends Node2D
## Prośba o komentarz po planszy „Koniec dema”. Z adresem strony klawisz akcji ją otwiera, a Esc idzie dalej;
## bez adresu (strona jeszcze nieopublikowana) klawisz akcji idzie dalej.

signal closed

const VIEW := Vector2(480, 270)
const HINT_TOP := 232.0
const GUARD_TIME := 1.0  ## tyle nie słucha klawiszy, żeby nikt nie przeklikał przez przypadek

var url := ""

var _wait := GUARD_TIME


func _init(page_url: String) -> void:
	url = page_url


func _ready() -> void:
	var black := ColorRect.new()
	black.color = Color.BLACK
	black.size = VIEW
	add_child(black)
	_add_text(tr("DEMO_FEEDBACK"), Rect2(20, 60, 440, 140), UiStyle.COLOR_WINDOW)
	_add_text(ControlNames.fill(tr(hint_key(url))), Rect2(20, HINT_TOP, 440, UiStyle.LINE_HEIGHT), UiStyle.COLOR_ROW)


static func hint_key(page_url: String) -> String:
	return "DEMO_FEEDBACK_CONTINUE" if page_url.is_empty() else "DEMO_FEEDBACK_OPEN"


func _process(delta: float) -> void:
	_wait -= delta


func _unhandled_input(event: InputEvent) -> void:
	var accept := event.is_action_pressed("ui_accept")
	if _wait > 0.0 or not (accept or event.is_action_pressed("ui_cancel")):
		return
	get_viewport().set_input_as_handled()
	if accept and not url.is_empty():
		OS.shell_open(url)
		return  # po powrocie ze strony Esc zamyka planszę
	set_process_unhandled_input(false)
	closed.emit()


func _add_text(text: String, area: Rect2, color: Color) -> void:
	var label := UiStyle.make_label(text, color)
	label.position = area.position
	label.size = area.size
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(label)
