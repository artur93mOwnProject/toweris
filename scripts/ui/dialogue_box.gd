class_name DialogueBox
extends CanvasLayer
## Okno dialogu na dole ekranu (albo u góry, gdy na dole stoi bohater, `at_top`): imię mówcy w zakładce nad oknem (narrator bez imienia),
## tekst pisany jak maszyną do pisania i migająca strzałka, gdy można iść dalej.
## Logika przebiegu jest w DialogueRunner; to okno tylko wyświetla i przekazuje Enter.
## Użycie: add_child(box); box.play(dialogue); await box.finished

signal finished
signal chosen(choice: DialogueChoice)  ## odpowiedź gracza

const PORTRAITS: PortraitBook = preload("res://data/portraits.tres")
const SCREEN := Vector2(480, 270)
const MARGIN := 8.0 + UiStyle.FRAME_OVERHANG  ## ramka z pąkami wystaje poza okno
const BOX_HEIGHT := 64.0
const PADDING := Vector2(14, 4)  ## z boku więcej: łodyżka ramki wchodzi kilka pikseli w okno
const NAME_TAB_SIZE := Vector2(96, 18)  ## najmniejsza; długie imię ją poszerza
const NAME_TAB_PADDING := 8.0  ## papier po bokach imienia
const NAME_TAB_OFFSET := Vector2(8, -14)  # zakładka z imieniem nachodzi na górną ramkę okna
const ARROW_POINTS := [Vector2(0, 0), Vector2(8, 0), Vector2(4, 4)]  # trójkąt w dół (czcionka nie ma ▼)
const ARROW_MARGIN := Vector2(16, 12)  # od prawego dolnego rogu okna
const ARROW_BLINK_TIME := 0.4
const TALK_EVERY := 4  ## co tyle liter słychać głos mówcy (narrator pisze po cichu)
const PORTRAIT_SIZE := 64.0  ## grafika portretu (piksele)
const PORTRAIT_PADDING := 2.0  ## papier wokół portretu
const CHOICES_GAP := 14.0  ## lista odpowiedzi nad oknem (pąki ramki wystają)
const PORTRAIT_GAP := 2.0  ## odstęp portretu od okna (nad zakładką z imieniem albo pod oknem u góry)

## Okno u góry ekranu zamiast na dole; ustaw przed dodaniem do drzewa.
var at_top := false

var _runner := DialogueRunner.new()
var _text: Label
var _name_tab: Panel
var _name: Label
var _arrow: Polygon2D
var _box_rect: Rect2
var _portrait_panel: Panel
var _portrait: TextureRect
var _blink := 0.0
var _choice_list: ChoiceList  # null = nie ma teraz wyboru


func _ready() -> void:
	_build()
	_runner.line_started.connect(_show_line)
	_runner.finished.connect(_on_finished)
	_runner.choices_offered.connect(_show_choices)
	_runner.chosen.connect(chosen.emit)


## Czy okno na dole zasłoniłoby postać, której stopy są na wysokości `focus_y` ekranu (piksele).
static func covers_bottom(focus_y: float) -> bool:
	return focus_y > SCREEN.y - MARGIN - BOX_HEIGHT


## Szerokość zakładki dla imienia szerokiego na `text_width` pikseli.
static func name_tab_width(text_width: float) -> float:
	return maxf(NAME_TAB_SIZE.x, ceilf(text_width) + NAME_TAB_PADDING * 2.0)


## Prostokąt ramki z portretem: nad zakładką z imieniem (okno na dole) albo pod oknem (okno u góry).
static func portrait_rect(box_rect: Rect2, at_top: bool) -> Rect2:
	var side := PORTRAIT_SIZE + PORTRAIT_PADDING * 2.0
	var x := box_rect.position.x + NAME_TAB_OFFSET.x
	var y := box_rect.end.y + PORTRAIT_GAP if at_top else box_rect.position.y + NAME_TAB_OFFSET.y - PORTRAIT_GAP - side
	return Rect2(x, y, side, side)


func play(dialogue: Dialogue) -> void:
	_runner.start(dialogue)


func _process(delta: float) -> void:
	if not _runner.is_running():
		return
	_runner.update(delta)
	var shown := _runner.typewriter.visible_characters()
	if shown / TALK_EVERY > _text.visible_characters / TALK_EVERY and not _runner.current_line().is_narration():
		Sound.play(&"talk")
	_text.visible_characters = shown
	_blink = fmod(_blink + delta, ARROW_BLINK_TIME * 2.0)
	_arrow.visible = _runner.typewriter.is_done() and _choice_list == null and _blink < ARROW_BLINK_TIME


func _unhandled_input(event: InputEvent) -> void:
	if _choice_list:
		_choose_with(event)
		return
	if _runner.is_running() and event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		if _runner.typewriter.is_done():
			Sound.play(&"cursor")
		_runner.confirm()


func _show_line(line: DialogueLine) -> void:
	if not line.sound.is_empty():
		Sound.play(StringName(line.sound))
	_name_tab.visible = not line.is_narration()
	_name.text = line.speaker_name()
	_name_tab.size.x = name_tab_width(_name.get_minimum_size().x)
	_text.text = line.message()
	_text.visible_characters = 0
	_text.add_theme_color_override("font_color",
			UiStyle.COLOR_INK_NARRATION if line.is_narration() else UiStyle.COLOR_INK)
	_arrow.hide()
	_blink = 0.0
	_portrait.texture = PORTRAITS.portrait_for(line)
	_portrait_panel.visible = _portrait.texture != null


## Lista odpowiedzi przy prawym brzegu okna: nad nim albo pod nim, gdy okno jest u góry.
func _show_choices(choices: Array[DialogueChoice]) -> void:
	var texts := PackedStringArray()
	for choice in choices:
		texts.append(tr(choice.text))
	_choice_list = ChoiceList.new(texts)
	var y := _box_rect.end.y + CHOICES_GAP if at_top else _box_rect.position.y - CHOICES_GAP - _choice_list.size.y
	_choice_list.position = Vector2(_box_rect.end.x - _choice_list.size.x, y)
	add_child(_choice_list)


func _choose_with(event: InputEvent) -> void:
	var step := MenuCursor.step_from(event)
	if step != 0:
		_choice_list.move(step)
		Sound.play(&"cursor")
	elif event.is_action_pressed("ui_accept"):
		var index := _choice_list.index()
		_choice_list.queue_free()
		_choice_list = null
		Sound.play(&"confirm")
		_runner.choose(index)
	else:
		return
	get_viewport().set_input_as_handled()


func _on_finished() -> void:
	finished.emit()
	queue_free()


func _build() -> void:
	var top := MARGIN - NAME_TAB_OFFSET.y if at_top else SCREEN.y - MARGIN - BOX_HEIGHT
	var box_rect := Rect2(MARGIN, top, SCREEN.x - MARGIN * 2.0, BOX_HEIGHT)
	_box_rect = box_rect
	var box := UiStyle.make_panel(box_rect, true)
	add_child(box)

	_text = UiStyle.make_label("")
	_text.position = PADDING
	_text.size = box_rect.size - PADDING * 2.0
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_text)

	_arrow = Polygon2D.new()
	_arrow.polygon = PackedVector2Array(ARROW_POINTS)
	_arrow.color = UiStyle.COLOR_INK_HIGHLIGHT
	_arrow.position = box_rect.size - ARROW_MARGIN
	_arrow.hide()
	box.add_child(_arrow)

	_name_tab = UiStyle.make_panel(Rect2(box_rect.position + NAME_TAB_OFFSET, NAME_TAB_SIZE))
	add_child(_name_tab)
	_name = UiStyle.make_label("", UiStyle.COLOR_INK_HIGHLIGHT)
	_name.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_name_tab.add_child(_name)
	_name_tab.hide()

	_portrait_panel = UiStyle.make_panel(portrait_rect(box_rect, at_top))
	add_child(_portrait_panel)
	_portrait = TextureRect.new()
	_portrait.position = Vector2.ONE * PORTRAIT_PADDING
	_portrait.size = Vector2.ONE * PORTRAIT_SIZE
	_portrait_panel.add_child(_portrait)
	_portrait_panel.hide()
