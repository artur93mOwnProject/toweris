class_name TitleOptions
extends Panel
## Ustawienia na ekranie tytułowym: papierowe okno z tymi samymi wierszami co zakładka System i ściągą ze sterowania.

signal closed

const LIST_RECT := Rect2(110, 36, 260, 200)
const LIST := Rect2(10, 32, 240, 156)
const SHEET_RECT := Rect2(8, 24, 464, 222)  ## ściąga ma trzy kolumny
const PADDING := Vector2(18, 8)

var _cursor := MenuCursor.new()
var _back: StripedPanel
var _list: IconList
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
	_back = StripedPanel.new(LIST, _cursor.count, IconList.ROW_HEIGHT)
	add_child(_back)
	_list = IconList.new(LIST.position + Vector2.ONE, LIST.size.x - 2.0, _cursor.count)
	add_child(_list)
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
	_back.visible = not open
	_list.visible = not open


func _place(rect: Rect2) -> void:
	position = rect.position
	size = rect.size


func _refresh() -> void:
	_heading.text = tr("TITLE_OPTIONS")
	var entries: Array[IconList.Entry] = []
	for setting in SettingRows.ALL:
		entries.append(IconList.Entry.new(_icon(SettingRows.ICONS[setting]), SettingRows.title(setting), SettingRows.value(setting)))
	entries.append(IconList.Entry.new(_icon("controls"), tr("SYSTEM_CONTROLS")))
	entries.append(IconList.Entry.new(_icon("quit_game"), tr("SYSTEM_BACK")))
	_list.show_entries(entries, _cursor.index)


func _icon(file: String) -> Texture2D:
	return load(SystemPage.ICONS % file)
