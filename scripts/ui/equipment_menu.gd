class_name EquipmentMenu
extends CanvasLayer
## Ekran ekwipunku (Esc na mapie): statystyki postaci, założona broń i wybór broni z plecaka
## z podglądem ataku. Enter = wybierz, Esc = wróć / zamknij. Zatrzymuje świat, dopóki jest otwarty.
## Zasady zakładania są w Equipment; tu tylko wyświetlanie i wejście.

signal closed

enum Mode { SLOTS, CHOOSE }

const LAYER := 50
const PANEL := Rect2(40, 20, 400, 230)
const LIST_PANEL := Rect2(220, 84, 204, 100)
const INFO_PANEL := Rect2(40, 196, 400, 54)
const PADDING := Vector2(12, 8)
const LINE_HEIGHT := 14.0
const CURSOR := "> "
const NO_CURSOR := "   "

var _battler: Battler
var _inventory: Inventory
var _mode := Mode.SLOTS
var _cursor := MenuCursor.new()
var _choices: Array[Item] = []

var _stats: Label
var _weapon_row: Label
var _list_panel: Panel
var _list_rows: Array[Label] = []
var _info: Label
var _hint: Label


## Pokazuje menu dla postaci `battler` i plecaka `inventory`; `closed` po zamknięciu.
func open(battler: Battler, inventory: Inventory) -> void:
	_battler = battler
	_inventory = inventory
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("move_up") or event.is_action_pressed("ui_up"):
		_cursor.move(-1)
	elif event.is_action_pressed("move_down") or event.is_action_pressed("ui_down"):
		_cursor.move(1)
	elif event.is_action_pressed("ui_accept"):
		_confirm()
	elif event.is_action_pressed("ui_cancel"):
		_back()
	else:
		return
	get_viewport().set_input_as_handled()
	if is_inside_tree():
		_refresh()


func _confirm() -> void:
	if _mode == Mode.SLOTS:
		_mode = Mode.CHOOSE
		_choices = _battler.equipment.weapon_choices(_inventory)
		_cursor.index = 0
		_cursor.count = _choices.size()
	elif not _choices.is_empty():
		var choice := _choices[_cursor.index]
		if choice:
			_battler.equipment.equip(choice, _inventory)
		else:
			_battler.equipment.unequip_weapon(_inventory)
		_back()


func _back() -> void:
	if _mode == Mode.CHOOSE:
		_mode = Mode.SLOTS
		_cursor.index = 0
		_cursor.count = 1
		return
	closed.emit()
	queue_free()


func _refresh() -> void:
	var attack := _battler.attack_with(_battler.equipment.weapon)
	_stats.text = tr("EQUIP_STATS") % [_battler.display_name(), _battler.level, attack.x, attack.y]
	var weapon := _battler.equipment.weapon
	_weapon_row.text = "%s%s %s" % [CURSOR if _mode == Mode.SLOTS else NO_CURSOR, tr("EQUIP_WEAPON"), _item_name(weapon)]
	_weapon_row.add_theme_color_override("font_color", UiStyle.COLOR_HIGHLIGHT if _mode == Mode.SLOTS else UiStyle.COLOR_TEXT)
	_list_panel.visible = _mode == Mode.CHOOSE
	for i in _list_rows.size():
		var row := _list_rows[i]
		row.visible = _mode == Mode.CHOOSE and i < _choices.size()
		if row.visible:
			var active := i == _cursor.index
			row.text = (CURSOR if active else NO_CURSOR) + (_item_name(_choices[i]) if _choices[i] else tr("EQUIP_REMOVE"))
			row.add_theme_color_override("font_color", UiStyle.COLOR_HIGHLIGHT if active else UiStyle.COLOR_TEXT)
	_info.text = _info_text()


## Opis i podgląd ataku dla wskazanej rzeczy.
func _info_text() -> String:
	if _mode == Mode.SLOTS:
		var weapon := _battler.equipment.weapon
		return tr(weapon.description) if weapon else ""
	if _choices.is_empty():
		return tr("EQUIP_EMPTY")
	var choice := _choices[_cursor.index]
	var now := _battler.attack_with(_battler.equipment.weapon)
	var after := _battler.attack_with(choice)
	var preview := tr("EQUIP_PREVIEW") % [now.x, now.y, after.x, after.y]
	return "%s\n%s" % [tr(choice.description) if choice else "", preview]


func _item_name(item: Item) -> String:
	return tr(item.display_name) if item else tr("EQUIP_NONE")


func _build() -> void:
	var main := UiStyle.make_panel(PANEL)
	add_child(main)
	var title := UiStyle.make_label(tr("EQUIP_TITLE"), UiStyle.COLOR_HIGHLIGHT)
	title.position = PADDING
	main.add_child(title)
	_stats = UiStyle.make_label("")
	_stats.position = PADDING + Vector2(0, LINE_HEIGHT * 1.5)
	main.add_child(_stats)
	_weapon_row = UiStyle.make_label("")
	_weapon_row.position = PADDING + Vector2(0, LINE_HEIGHT * 3.5)
	main.add_child(_weapon_row)
	_hint = UiStyle.make_label(tr("EQUIP_HINT"), UiStyle.COLOR_DISABLED)
	_hint.position = Vector2(PANEL.size.x - 150, PADDING.y)
	main.add_child(_hint)

	_list_panel = UiStyle.make_panel(LIST_PANEL)
	add_child(_list_panel)
	var max_rows := int((LIST_PANEL.size.y - PADDING.y * 2) / LINE_HEIGHT)
	for i in max_rows:
		var row := UiStyle.make_label("")
		row.position = PADDING + Vector2(0, LINE_HEIGHT * i)
		_list_panel.add_child(row)
		_list_rows.append(row)

	var info_panel := UiStyle.make_panel(INFO_PANEL)
	add_child(info_panel)
	_info = UiStyle.make_label("", UiStyle.COLOR_NARRATION)
	_info.position = PADDING
	_info.size = INFO_PANEL.size - PADDING * 2
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_panel.add_child(_info)
	_cursor.count = 1
