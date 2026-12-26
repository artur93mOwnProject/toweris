class_name TitleScreen
extends Node2D
## Ekran tytułowy, od którego startuje gra: kadr z logo z intro i menu (Kontynuuj, Nowa gra, Wyjdź).
## Zasady menu są w TitleMenu, zapisy w SaveService.

const VIEW := Vector2(480, 270)
const MENU_POSITION := Vector2(108, 130)
const NOTE_RECT := Rect2(12, 226, 456, 36)  ## pytanie i podpowiedź albo wiadomość o pliku zapisu
const CURSOR := "> "
const NO_CURSOR := "   "
const TEXTS: Dictionary[TitleMenu.Entry, String] = {
	TitleMenu.Entry.CONTINUE: "TITLE_CONTINUE",
	TitleMenu.Entry.NEW_GAME: "TITLE_NEW_GAME",
	TitleMenu.Entry.QUIT: "TITLE_QUIT",
}

@export var sequence: IntroSequence  ## intro; ostatni kadr (z logo) jest tłem
@export_file("*.tscn") var intro_scene := ""

var _menu: TitleMenu
var _save: SaveData
var _rows: Array[Label] = []
var _note: Label
var _leaving := false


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
	if _leaving or Game.changing_map:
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
	_leaving = action != TitleMenu.Action.NONE
	match action:
		TitleMenu.Action.CONTINUE:
			Game.resume(_save)
		TitleMenu.Action.NEW_GAME:
			Game.reset()
			get_tree().change_scene_to_file.call_deferred(intro_scene)
		TitleMenu.Action.QUIT:
			get_tree().quit()


func _refresh() -> void:
	for i in _rows.size():
		var active := i == _menu.cursor.index
		_rows[i].text = (CURSOR if active else NO_CURSOR) + tr(TEXTS[_menu.entries[i]])
		_rows[i].add_theme_color_override("font_color", UiStyle.COLOR_HIGHLIGHT if active else UiStyle.COLOR_TEXT)
	if _menu.confirming:
		_note.text = tr("TITLE_NEW_GAME_ASK") + "\n" + ControlNames.fill(tr("TITLE_NEW_GAME_HINT"))
	else:
		_note.text = tr("TITLE_SAVE_PROBLEM") if SaveService.has_problem() else ""


func _build() -> void:
	var slide: IntroSlide = sequence.slides.back()
	var framing := slide.framing(1.0, VIEW)
	_add_picture(slide.texture, framing["position"], framing["scale"])
	_add_picture(slide.title_image, slide.title_center(VIEW), slide.title_image_scale())
	for i in _menu.entries.size():
		var row := UiStyle.make_label("")
		UiStyle.add_outline(row)
		row.position = MENU_POSITION + Vector2(0, UiStyle.LINE_HEIGHT * i)
		add_child(row)
		_rows.append(row)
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
