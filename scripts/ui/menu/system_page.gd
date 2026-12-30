class_name SystemPage
extends MenuPage
## Zakładka System: zapis gry, ustawienia (SettingRows; Enter albo w lewo i w prawo), ściąga ze sterowania
## oraz powrót do menu głównego i wyjście. Oba pytają o potwierdzenie i najpierw zapisują grę.

signal language_changed

enum Row { SAVE, CONTROLS, TITLE, QUIT }

const ORIGIN := Vector2(12, 4)
const LIST := Rect2(10, 4, 248, 200)
const CARD := Rect2(266, 4, 188, 200)
const TINT := Color("4a6ca0")  ## jak kafelki ikon
const ICONS := "res://assets/ui/system/%s.png"
const TITLE_SCENE := "res://scenes/title/title.tscn"
const TEXTS: Dictionary[Row, String] = {
	Row.SAVE: "SYSTEM_SAVE", Row.CONTROLS: "SYSTEM_CONTROLS", Row.TITLE: "SYSTEM_TITLE", Row.QUIT: "SYSTEM_QUIT",
}
const ASKS: Dictionary[Row, String] = {Row.TITLE: "SYSTEM_TITLE_ASK", Row.QUIT: "SYSTEM_QUIT_ASK"}
const ASK_HINTS: Dictionary[Row, String] = {Row.TITLE: "SYSTEM_TITLE_HINT", Row.QUIT: "SYSTEM_QUIT_HINT"}
const ROW_ICONS: Dictionary[Row, String] = {Row.SAVE: "save", Row.CONTROLS: "controls", Row.TITLE: "title", Row.QUIT: "quit_game"}
const FIRST_SETTING := 1  ## pod zapisem gry

var _cursor := MenuCursor.new()
var _confirming := false  ## pytanie przed wyjściem z gry
var _back: StripedPanel
var _list: IconList
var _card: DetailCard
var _message := ""  ## klucz wyniku ostatniego zapisu
var _save_game: Callable  ## funkcja () -> bool
var _sheet: ControlsSheet  ## otwarta ściąga; null = lista


func _init(save_game: Callable) -> void:
	_save_game = save_game


func _ready() -> void:
	_cursor.count = SettingRows.ALL.size() + Row.size()
	_back = StripedPanel.new(LIST, _cursor.count, IconList.ROW_HEIGHT)
	add_child(_back)
	_list = IconList.new(LIST.position + Vector2.ONE, LIST.size.x - 2.0, _cursor.count)
	add_child(_list)
	_card = DetailCard.new(CARD)
	add_child(_card)
	_refresh()


func handle(event: InputEvent) -> bool:
	if _sheet:
		if not (event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel")):
			return false
		_show_sheet(false)
	elif _confirming:
		if event.is_action_pressed("ui_accept"):
			_confirming = false
			_leave()
		elif event.is_action_pressed("ui_cancel"):
			_confirming = false
		else:
			return false
	elif event.is_action_pressed("move_up") or event.is_action_pressed("ui_up"):
		_move(-1)
	elif event.is_action_pressed("move_down") or event.is_action_pressed("ui_down"):
		_move(1)
	elif _setting() >= 0 and (MenuCursor.step_from(event) != 0 or event.is_action_pressed("ui_accept")):
		_change(_setting(), MenuCursor.step_from(event) if MenuCursor.step_from(event) != 0 else 1)
	elif event.is_action_pressed("ui_accept"):
		_accept(_row())
	else:
		return false
	_refresh()
	return true


func is_busy() -> bool:
	return _confirming or _sheet != null


func hint() -> String:
	if _sheet:
		return ControlNames.fill(tr("MENU_HINT_BACK"))
	return ControlNames.fill(tr(ASK_HINTS[_row()] if _confirming else "MENU_HINT_CHOOSE"))


## Ustawienie pod kursorem; -1 = kursor stoi na innym wierszu.
func _setting() -> int:
	var index := _cursor.index - FIRST_SETTING
	return SettingRows.ALL[index] if index >= 0 and index < SettingRows.ALL.size() else -1


func _row() -> Row:
	return Row.SAVE if _cursor.index < FIRST_SETTING else (_cursor.index - SettingRows.ALL.size()) as Row


func _move(step: int) -> void:
	_cursor.move(step)
	_message = ""


func _change(setting: SettingRows.Setting, step: int) -> void:
	SettingRows.change(setting, step)
	if setting == SettingRows.Setting.LANGUAGE:
		language_changed.emit()


func _accept(row: Row) -> void:
	match row:
		Row.SAVE:
			_save()
		Row.CONTROLS:
			_show_sheet(true)
		_:
			_message = ""
			_confirming = true


func _leave() -> void:
	var row := _row()
	if not _save():
		return
	if row == Row.QUIT:
		get_tree().quit()
	else:
		Game.play_scene(TITLE_SCENE)


## Zapisuje grę i pokazuje wynik; false = nie udało się.
func _save() -> bool:
	var saved: bool = _save_game.call()
	if saved:
		Sound.play(&"save")
	_message = "SYSTEM_SAVED" if saved else "SYSTEM_SAVE_FAILED"
	return saved


func _show_sheet(open: bool) -> void:
	if open:
		_sheet = ControlsSheet.new()
		_sheet.position = Vector2(ORIGIN.x, 0)
		add_child(_sheet)
	else:
		_sheet.queue_free()
		_sheet = null
	for part: Control in [_back, _list, _card]:
		part.visible = not open


func _refresh() -> void:
	var entries: Array[IconList.Entry] = []
	for i in _cursor.count:
		var setting := i - FIRST_SETTING
		if setting >= 0 and setting < SettingRows.ALL.size():
			var kind := SettingRows.ALL[setting]
			entries.append(IconList.Entry.new(_icon(SettingRows.ICONS[kind]), SettingRows.title(kind), SettingRows.value(kind)))
		else:
			var row := (0 if i < FIRST_SETTING else i - SettingRows.ALL.size()) as Row
			entries.append(IconList.Entry.new(_icon(ROW_ICONS[row]), tr(TEXTS[row])))
	_list.show_entries(entries, _cursor.index)
	var current := entries[_cursor.index]
	var body := tr("SYSTEM_INFO_" + (SettingRows.ICONS[_setting()] if _setting() >= 0 else ROW_ICONS[_row()]).to_upper())
	if _confirming:
		body = tr(ASKS[_row()])
	elif _message != "":
		body = tr(_message)
	_card.show_entry(current.icon, current.text, current.value, TINT, body)


func _icon(file: String) -> Texture2D:
	return load(ICONS % file)
