class_name SystemPage
extends MenuPage
## Zakładka System: zapis gry, język, losowe walki i głośność (Enter albo w lewo i w prawo; zostają w ustawieniach
## gracza) oraz wyjście z pytaniem o potwierdzenie, które najpierw zapisuje grę.

signal language_changed

enum Row { SAVE, LANGUAGE, BATTLES, MUSIC, EFFECTS, QUIT }

const ORIGIN := Vector2(12, 8)
const LINE_HEIGHT := UiStyle.LINE_HEIGHT
const CURSOR := "> "
const NO_CURSOR := "   "

var _cursor := MenuCursor.new()
var _confirming := false  ## pytanie przed wyjściem z gry
var _rows: Array[Label] = []
var _question: Label
var _message := ""  ## klucz wyniku ostatniego zapisu
var _save_game: Callable  ## funkcja () -> bool


func _init(save_game: Callable) -> void:
	_save_game = save_game


func _ready() -> void:
	_cursor.count = Row.size()
	for i in Row.size():
		var row := UiStyle.make_label("")
		row.position = ORIGIN + Vector2(0, LINE_HEIGHT * i)
		add_child(row)
		_rows.append(row)
	_question = UiStyle.make_label("", UiStyle.COLOR_INK_NARRATION)
	_question.position = ORIGIN + Vector2(0, LINE_HEIGHT * (Row.size() + 1))
	add_child(_question)
	_refresh()


func handle(event: InputEvent) -> bool:
	if _confirming:
		if event.is_action_pressed("ui_accept"):
			_confirming = false
			if _save():
				get_tree().quit()
		elif event.is_action_pressed("ui_cancel"):
			_confirming = false
		else:
			return false
	elif event.is_action_pressed("move_up") or event.is_action_pressed("ui_up"):
		_move(-1)
	elif event.is_action_pressed("move_down") or event.is_action_pressed("ui_down"):
		_move(1)
	elif _cursor.index == Row.LANGUAGE and MenuCursor.step_from(event) != 0:
		_change_language(MenuCursor.step_from(event))
	elif _cursor.index == Row.BATTLES and MenuCursor.step_from(event) != 0:
		_toggle_battles()
	elif _cursor.index in [Row.MUSIC, Row.EFFECTS] and MenuCursor.step_from(event) != 0:
		_change_volume(_cursor.index, MenuCursor.step_from(event))
	elif event.is_action_pressed("ui_accept"):
		match _cursor.index:
			Row.SAVE:
				_save()
			Row.LANGUAGE:
				_change_language(1)
			Row.BATTLES:
				_toggle_battles()
			Row.MUSIC, Row.EFFECTS:
				_change_volume(_cursor.index, 1)
			Row.QUIT:
				_message = ""
				_confirming = true
	else:
		return false
	_refresh()
	return true


func is_busy() -> bool:
	return _confirming


func hint() -> String:
	return ControlNames.fill(tr("SYSTEM_QUIT_HINT")) if _confirming else ControlNames.fill(tr("MENU_HINT_CHOOSE"))


func _move(step: int) -> void:
	_cursor.move(step)
	_message = ""


## Zapisuje grę i pokazuje wynik; false = nie udało się.
func _save() -> bool:
	var saved: bool = _save_game.call()
	if saved:
		Sound.play(&"save")
	_message = "SYSTEM_SAVED" if saved else "SYSTEM_SAVE_FAILED"
	return saved


func _change_language(step: int) -> void:
	var locales := TranslationServer.get_loaded_locales()
	var current := locales.find(TranslationServer.get_locale())
	TranslationServer.set_locale(locales[posmod(current + step, locales.size())])
	SaveService.save_settings()
	language_changed.emit()


func _toggle_battles() -> void:
	Game.random_battles = not Game.random_battles
	SaveService.save_settings()


func _change_volume(row: Row, step: int) -> void:
	if row == Row.MUSIC:
		Sound.music_volume += step
	else:
		Sound.effects_volume += step
	SaveService.save_settings()


func _refresh() -> void:
	var battles := tr("SYSTEM_ON") if Game.random_battles else tr("SYSTEM_OFF")
	var texts: Array[String] = [tr("SYSTEM_SAVE"), tr("SYSTEM_LANGUAGE") % tr("LANGUAGE_NAME"), tr("SYSTEM_BATTLES") % battles,
			tr("SYSTEM_MUSIC") % Sound.music_volume, tr("SYSTEM_EFFECTS") % Sound.effects_volume,
			tr("SYSTEM_QUIT")]
	for i in _rows.size():
		var active := i == _cursor.index
		_rows[i].text = (CURSOR if active else NO_CURSOR) + texts[i]
		UiStyle.paint_choice(_rows[i], active)
	_question.text = tr("SYSTEM_QUIT_ASK") if _confirming else tr(_message)
