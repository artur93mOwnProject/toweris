class_name TitleScreen
extends Node2D
## Ekran tytułowy, od którego startuje gra: kadr z logo z intro i menu (Kontynuuj, Nowa gra, Ustawienia, Autorzy,
## Wyjdź). Zasady menu są w TitleMenu, zapisy w SaveService, ustawienia w TitleOptions.

const VIEW := Vector2(480, 270)
const MENU_POSITION := Vector2(48, 126)
const PETAL_OFFSET := Vector2(-12, 10)  ## płatek przed wybraną pozycją
const PETAL_SCALE := 1.4
const PETAL_RIM := 2.6  ## ciemny obrys, jak wokół liter
const ROW_SLIDE := 4.0  ## wybrana pozycja wysuwa się o tyle pikseli
const SLIDE_TIME := 0.12
const VERSION_RECT := Rect2(360, 248, 112, 18)
const NOTE_RECT := Rect2(12, 226, 456, 36)  ## pytanie i podpowiedź albo wiadomość o pliku zapisu
const TEXTS: Dictionary[TitleMenu.Entry, String] = {
	TitleMenu.Entry.CONTINUE: "TITLE_CONTINUE",
	TitleMenu.Entry.NEW_GAME: "TITLE_NEW_GAME",
	TitleMenu.Entry.OPTIONS: "TITLE_OPTIONS",
	TitleMenu.Entry.CREDITS: "TITLE_CREDITS",
	TitleMenu.Entry.QUIT: "TITLE_QUIT",
}

@export var sequence: IntroSequence  ## intro; ostatni kadr (z logo) jest tłem
@export_file("*.tscn") var intro_scene := ""
@export var credits: Credits

var _menu: TitleMenu
var _save: SaveData
var _rows: Array[Label] = []
var _note: Label
var _leaving := false
var _petal: Polygon2D  ## kursor
var _version: Label
var _options: TitleOptions  ## otwarte ustawienia albo null
var _credits: Node2D  ## napisy na czarnym tle albo null


func _ready() -> void:
	SaveService.open()  # najpierw język z ustawień
	_save = SaveService.latest()
	_menu = TitleMenu.new(_save != null)
	ScreenRendering.set_smooth(get_tree().root, true)
	_build()
	_refresh()


func _exit_tree() -> void:
	ScreenRendering.set_smooth(get_tree().root, false)  # mapy to pixel art; intro włącza gładkie samo


func _unhandled_input(event: InputEvent) -> void:
	if _leaving or Game.changing_map or _credits:
		return
	if _options:
		if _options.handle(event):
			Sound.menu(event)
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_accept"):
		_run(_menu.accept())
	elif event.is_action_pressed("ui_cancel"):
		_menu.cancel()
	elif MenuCursor.step_from(event) != 0:
		_menu.move(MenuCursor.step_from(event))
	else:
		return
	Sound.menu(event)
	if is_inside_tree():
		get_viewport().set_input_as_handled()
	_refresh()


func _run(action: TitleMenu.Action) -> void:
	_leaving = action in [TitleMenu.Action.CONTINUE, TitleMenu.Action.NEW_GAME, TitleMenu.Action.QUIT]
	match action:
		TitleMenu.Action.CONTINUE:
			Game.resume(_save)
		TitleMenu.Action.NEW_GAME:
			Game.reset()
			get_tree().change_scene_to_file.call_deferred(intro_scene)
		TitleMenu.Action.OPTIONS:
			_open_options()
		TitleMenu.Action.CREDITS:
			_play_credits()
		TitleMenu.Action.QUIT:
			get_tree().quit()


func _open_options() -> void:
	_options = TitleOptions.new()
	add_child(_options)
	_show_menu(false)
	await _options.closed
	_options.queue_free()
	_options = null
	_show_menu(true)
	_refresh()  # mógł zmienić się język


func _play_credits() -> void:
	_credits = Node2D.new()
	add_child(_credits)
	var dark := ColorRect.new()
	dark.color = Color.BLACK
	dark.size = VIEW
	_credits.add_child(dark)
	var view := CreditsView.new()
	_credits.add_child(view)
	view.play(credits)
	await view.finished
	_credits.queue_free()
	_credits = null


func _show_menu(shown: bool) -> void:
	for row in _rows:
		row.visible = shown
	_petal.visible = shown
	_note.visible = shown


func _refresh() -> void:
	for i in _rows.size():
		var active := i == _menu.cursor.index
		_rows[i].text = tr(TEXTS[_menu.entries[i]])
		_rows[i].add_theme_color_override("font_color", UiStyle.COLOR_HIGHLIGHT if active else UiStyle.COLOR_TEXT)
		create_tween().tween_property(_rows[i], "position:x", MENU_POSITION.x + (ROW_SLIDE if active else 0.0), SLIDE_TIME)
	_petal.position = MENU_POSITION + PETAL_OFFSET + Vector2(ROW_SLIDE, UiStyle.LINE_HEIGHT * _menu.cursor.index)
	_version.text = tr("TITLE_VERSION") % ProjectSettings.get_setting("application/config/version")
	if _menu.confirming:
		_note.text = tr("TITLE_NEW_GAME_ASK") + "\n" + ControlNames.fill(tr("TITLE_NEW_GAME_HINT"))
	elif SaveService.has_problem():
		_note.text = tr("TITLE_SAVE_PROBLEM")
	else:
		_note.text = SaveSummary.text(_save) if _menu.entries[_menu.cursor.index] == TitleMenu.Entry.CONTINUE else ""


func _build() -> void:
	var slide: IntroSlide = sequence.slides.back()
	var framing := slide.framing(1.0, VIEW)
	_add_picture(slide.texture, framing["position"], framing["scale"])
	_add_picture(slide.title_image, slide.title_center(VIEW), slide.title_image_scale())
	add_child(TitlePetals.new())
	for i in _menu.entries.size():
		var row := UiStyle.make_label("")
		UiStyle.add_outline(row)
		row.position = MENU_POSITION + Vector2(0, UiStyle.LINE_HEIGHT * i)
		add_child(row)
		_rows.append(row)
	_petal = Polygon2D.new()
	_petal.polygon = TitlePetals.shape()
	_petal.color = UiStyle.COLOR_HIGHLIGHT
	_petal.scale = Vector2.ONE * PETAL_SCALE
	var rim := Line2D.new()
	rim.points = TitlePetals.shape()
	rim.closed = true
	rim.width = PETAL_RIM
	rim.default_color = UiStyle.COLOR_OUTLINE
	rim.show_behind_parent = true
	_petal.add_child(rim)
	add_child(_petal)
	_version = UiStyle.make_label("", UiStyle.COLOR_TEXT)
	UiStyle.add_outline(_version)
	_version.position = VERSION_RECT.position
	_version.size = VERSION_RECT.size
	_version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_version)
	_note = UiStyle.make_label("", UiStyle.COLOR_TEXT)
	UiStyle.add_outline(_note)
	_note.position = NOTE_RECT.position
	_note.size = NOTE_RECT.size
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_note)


func _add_picture(texture: Texture2D, center: Vector2, scale_factor: float) -> void:
	var picture := Sprite2D.new()
	picture.texture = texture
	picture.position = center
	picture.scale = Vector2.ONE * scale_factor
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR  # malowany obraz, nie pixel art
	add_child(picture)
