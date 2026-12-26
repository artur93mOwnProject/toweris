class_name TitleOptions
extends Panel
## Ustawienia na ekranie tytułowym: papierowe okno z tymi samymi wierszami co zakładka System i ściągą ze sterowania.

signal closed

const LIST_RECT := Rect2(110, 46, 260, 178)
const SHEET_RECT := Rect2(22, 24, 436, 222)  ## ściąga ma trzy kolumny
const PADDING := Vector2(18, 8)
const CURSOR := "> "
const NO_CURSOR := "   "

var _cursor := MenuCursor.new()
var _labels: Array[Label] = []
var _heading: Label
var _sheet: ControlsSheet  ## otwarta ściąga; null = lista


func _init() -> void:
	add_theme_stylebox_override("panel", UiStyle.window_style(true))
	_cursor.count = SettingRows.ALL.size() + 2  # sterowanie i powrót


func _ready() -> void:
	_heading = UiStyle.make_label("", UiStyle.COLOR_INK_NARRATION)
	_heading.position = Vector2(0, PADDING.y)
	_heading.size.x = LIST_RECT.size.x
	_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_heading)
	_place(LIST_RECT)
	for i in _cursor.count:
		var label := UiStyle.make_label("")
		label.position = PADDING + Vector2(0, UiStyle.LINE_HEIGHT * (i + 1.5))
		add_child(label)
		_labels.append(label)
	_refresh()


## Obsługuje klawisz; false = nic nie znaczył.
func handle(event: InputEvent) -> bool:
	var step := MenuCursor.step_from(event)
	var accepted := event.is_action_pressed("ui_accept")
	if _sheet:
		if not (accepted or event.is_action_pressed("ui_cancel")):
			return false
		_show_sheet(false)
	elif event.is_action_pressed("ui_cancel") or (accepted and _cursor.index == _cursor.count - 1):
		closed.emit()
		return true
	elif _is_vertical(event):
		_cursor.move(step)
	elif _cursor.index < SettingRows.ALL.size() and (accepted or step != 0):
		SettingRows.change(SettingRows.ALL[_cursor.index], step if step != 0 else 1)
	elif accepted:
		_show_sheet(true)
	else:
		return false
	_refresh()
	return true


static func _is_vertical(event: InputEvent) -> bool:
	return ["move_up", "ui_up", "move_down", "ui_down"].any(func(a: String) -> bool: return event.is_action_pressed(a))


func _show_sheet(open: bool) -> void:
	if open:
		_sheet = ControlsSheet.new()
		_sheet.position = Vector2(PADDING.x, 2)
		add_child(_sheet)
	else:
		_sheet.queue_free()
		_sheet = null
	_place(SHEET_RECT if open else LIST_RECT)
	_heading.visible = not open
	for label in _labels:
		label.visible = not open


func _place(rect: Rect2) -> void:
	position = rect.position
	size = rect.size


func _refresh() -> void:
	_heading.text = tr("TITLE_OPTIONS")
	for i in _labels.size():
		var active := i == _cursor.index
		var text := tr("SYSTEM_BACK") if i == _labels.size() - 1 else tr("SYSTEM_CONTROLS")
		if i < SettingRows.ALL.size():
			text = SettingRows.text(SettingRows.ALL[i])
		_labels[i].text = (CURSOR if active else NO_CURSOR) + text
		UiStyle.paint_choice(_labels[i], active)
