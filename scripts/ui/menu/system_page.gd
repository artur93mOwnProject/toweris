class_name SystemPage
extends MenuPage
## Zakładka System: zapis gry, ustawienia (SettingRows; Enter albo w lewo i w prawo), ściąga ze sterowania
## oraz powrót do menu głównego i wyjście. Oba pytają o potwierdzenie i najpierw zapisują grę.

signal language_changed

enum Row { SAVE, CONTROLS, TITLE, QUIT }

const ORIGIN := Vector2(12, 4)
const LINE_HEIGHT := UiStyle.LINE_HEIGHT
const CURSOR := "> "
const NO_CURSOR := "   "
const TITLE_SCENE := "res://scenes/title/title.tscn"
const TEXTS: Dictionary[Row, String] = {
	Row.SAVE: "SYSTEM_SAVE", Row.CONTROLS: "SYSTEM_CONTROLS", Row.TITLE: "SYSTEM_TITLE", Row.QUIT: "SYSTEM_QUIT",
}
const ASKS: Dictionary[Row, String] = {Row.TITLE: "SYSTEM_TITLE_ASK", Row.QUIT: "SYSTEM_QUIT_ASK"}
const ASK_HINTS: Dictionary[Row, String] = {Row.TITLE: "SYSTEM_TITLE_HINT", Row.QUIT: "SYSTEM_QUIT_HINT"}
const FIRST_SETTING := 1  ## pod zapisem gry

var _cursor := MenuCursor.new()
var _confirming := false  ## pytanie przed wyjściem z gry
var _labels: Array[Label] = []
var _question: Label
var _message := ""  ## klucz wyniku ostatniego zapisu
var _save_game: Callable  ## funkcja () -> bool
var _sheet: ControlsSheet  ## otwarta ściąga; null = lista


func _init(save_game: Callable) -> void:
	_save_game = save_game


func _ready() -> void:
	_cursor.count = SettingRows.ALL.size() + Row.size()
	for i in _cursor.count:
		var label := UiStyle.make_label("")
		label.position = ORIGIN + Vector2(0, LINE_HEIGHT * i)
		add_child(label)
		_labels.append(label)
	_question = UiStyle.make_label("", UiStyle.COLOR_INK_NARRATION)
	_question.position = ORIGIN + Vector2(0, LINE_HEIGHT * (_cursor.count + 0.5))
	add_child(_question)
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
	for label in _labels:
		label.visible = not open
	_question.visible = not open


func _refresh() -> void:
	for i in _labels.size():
		var active := i == _cursor.index
		var setting := i - FIRST_SETTING
		var text: String
		if setting >= 0 and setting < SettingRows.ALL.size():
			text = SettingRows.text(SettingRows.ALL[setting])
		else:
			text = tr(TEXTS[(0 if i < FIRST_SETTING else i - SettingRows.ALL.size()) as Row])
		_labels[i].text = (CURSOR if active else NO_CURSOR) + text
		UiStyle.paint_choice(_labels[i], active)
	_question.text = tr(ASKS[_row()]) if _confirming else tr(_message)
