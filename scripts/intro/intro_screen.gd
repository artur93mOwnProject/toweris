class_name IntroScreen
extends Node2D
## Ekran intro jak w anime: kadry z powolnym ruchem kamery, wejście i zejście z czerni, tekst narratora.
## Enter = następny kadr, Esc = pomiń intro. Po intro dialog na czarnym ekranie (głos mamy)
## i przejście na pierwszą mapę. Logika czasu jest w IntroTimeline, ruch kamery w IntroSlide.

const VIEW := Vector2(480, 270)
const TEXT_MARGIN := Vector2(24, 12)
const TEXT_HEIGHT := 48.0
const TITLE_BOX := Vector2(240, 60)  ## pole napisu tytułu; tekst wyśrodkowany w nim

@export var sequence: IntroSequence
@export_file("*.tscn") var next_map := ""
@export var next_spawn := Vector2i.ZERO

var _timeline := IntroTimeline.new()
var _picture: Sprite2D
var _text: Label
var _title: Label
var _logo: Sprite2D


func _ready() -> void:
	ScreenRendering.set_smooth(get_tree().root, true)
	_build()
	_timeline.slide_started.connect(_show_slide)
	_timeline.finished.connect(_on_finished)
	_timeline.start(sequence.durations())


func _process(delta: float) -> void:
	if _timeline.is_finished():
		return
	_timeline.update(delta)
	if not _timeline.is_finished():
		_apply_camera()


func _unhandled_input(event: InputEvent) -> void:
	if _timeline.is_finished():
		return
	if event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_timeline.next_slide()
	elif event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_timeline.skip()


func _show_slide(index: int) -> void:
	var slide := sequence.slides[index]
	_picture.texture = slide.texture
	_text.text = tr(slide.text) if not slide.text.is_empty() else ""
	_title.text = tr(slide.title) if not slide.title.is_empty() else ""
	_title.position = slide.title_center(VIEW) - _title.size / 2.0
	_logo.texture = slide.title_image
	_logo.scale = Vector2.ONE * slide.title_image_scale()
	_logo.position = slide.title_center(VIEW)
	_apply_camera()


func _apply_camera() -> void:
	var slide := sequence.slides[_timeline.index]
	var framing := slide.framing(_timeline.progress(), VIEW)
	_picture.scale = Vector2.ONE * float(framing["scale"])
	_picture.position = framing["position"]
	var light := _timeline.brightness()
	_picture.modulate = Color(light, light, light)
	_text.modulate.a = light
	_title.modulate.a = light * slide.title_alpha(_timeline.progress())
	_logo.modulate.a = _title.modulate.a


func _on_finished() -> void:
	_hide_slides()
	await DialogueService.play(sequence.outro_dialogue)
	Game.change_map(next_map, next_spawn, Vector2i.DOWN)


func _hide_slides() -> void:
	_picture.hide()
	_text.hide()
	_title.hide()
	_logo.hide()
	ScreenRendering.set_smooth(get_tree().root, false)  # dialog i mapy to już pixel art


func _build() -> void:
	var black := ColorRect.new()
	black.color = Color.BLACK
	black.size = VIEW
	add_child(black)

	_picture = Sprite2D.new()
	_picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR  # malowane kadry: gładko, nie pikselowo
	add_child(_picture)

	_text = UiStyle.make_label("", UiStyle.COLOR_NARRATION)
	UiStyle.add_outline(_text)
	_text.position = Vector2(TEXT_MARGIN.x, VIEW.y - TEXT_HEIGHT - TEXT_MARGIN.y)
	_text.size = Vector2(VIEW.x - TEXT_MARGIN.x * 2.0, TEXT_HEIGHT)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_text)

	_title = UiStyle.make_label("", UiStyle.COLOR_TEXT)
	_title.add_theme_font_size_override("font_size", UiStyle.TITLE_FONT_SIZE)
	UiStyle.add_outline(_title, UiStyle.OUTLINE_SIZE * 2)
	_title.size = TITLE_BOX
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_title)

	_logo = Sprite2D.new()  # wyśrodkowany w punkcie tytułu
	_logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(_logo)
