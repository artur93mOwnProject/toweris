class_name ChapterCard
extends CanvasLayer
## Plansza końca rozdziału (np. „End of Prologue”): ekran ściemnia się do czerni, pojawia się logo
## TOWERIS i tytuł, gracz zamyka planszę Enterem, ekran wraca do gry. Na czas planszy grafika jest
## gładka (malowane logo), jak w intro. Użycie: add_child(card); await card.play("CHAPTER_END_PROLOGUE")

signal _confirmed

const SCREEN := Vector2(480, 270)
const LAYER := 60
const FADE_TIME := 0.8
const SHOW_TIME := 0.6
const LOGO := preload("res://assets/intro/logo.png")
const LOGO_WIDTH := 220.0
const LOGO_CENTER := Vector2(240, 105)
const TITLE_Y := 165.0
const HINT_Y := 240.0
const HINT_BLINK_TIME := 0.6

var _black: ColorRect
var _content: Control
var _hint: Label
var _waiting := false


func _ready() -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()


## Pokazuje planszę z tytułem (klucz tłumaczenia) i czeka, aż gracz ją zamknie.
func play(title_key: String) -> void:
	(_content.get_node("Title") as Label).text = tr(title_key)
	await _fade(_black, 1.0, FADE_TIME)
	ScreenRendering.set_smooth(get_tree().root, true)
	await _fade(_content, 1.0, SHOW_TIME)
	_waiting = true
	_blink_hint()
	await _confirmed
	await _fade(_content, 0.0, SHOW_TIME)
	ScreenRendering.set_smooth(get_tree().root, false)
	await _fade(_black, 0.0, FADE_TIME)
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if _waiting and event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_waiting = false
		_hint.hide()
		_confirmed.emit()


func _fade(item: CanvasItem, alpha: float, time: float) -> void:
	var tween := create_tween()
	tween.tween_property(item, "modulate:a", alpha, time)
	await tween.finished


func _blink_hint() -> void:
	var tween := create_tween().set_loops()
	tween.tween_property(_hint, "modulate:a", 0.3, HINT_BLINK_TIME)
	tween.tween_property(_hint, "modulate:a", 1.0, HINT_BLINK_TIME)


func _build() -> void:
	_black = ColorRect.new()
	_black.color = Color.BLACK
	_black.size = SCREEN
	_black.modulate.a = 0.0
	add_child(_black)

	_content = Control.new()
	_content.modulate.a = 0.0
	add_child(_content)
	var logo := Sprite2D.new()
	logo.texture = LOGO
	logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR  # malowane logo: gładko, nie pikselowo
	logo.scale = Vector2.ONE * (LOGO_WIDTH / LOGO.get_width())
	logo.position = LOGO_CENTER
	_content.add_child(logo)
	var title := _centered_label("Title", TITLE_Y, UiStyle.COLOR_HIGHLIGHT)
	title.add_theme_font_size_override("font_size", UiStyle.FONT_SIZE * 2)
	UiStyle.add_outline(title)
	_hint = _centered_label("Hint", HINT_Y, UiStyle.COLOR_NARRATION)
	_hint.text = ControlNames.fill(tr("CHAPTER_CONTINUE"))


func _centered_label(node_name: String, y: float, color: Color) -> Label:
	var label := UiStyle.make_label("", color)
	label.name = node_name
	label.position = Vector2(0, y)
	label.size = Vector2(SCREEN.x, 0)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_content.add_child(label)
	return label
