class_name EquipmentPage
extends MenuPage
## Statystyki postaci, założona broń i wybór broni z plecaka z podglądem ataku: zakładka Bohater,
## a w walce zawartość okna EquipmentMenu. Układ dopasowuje się do rozmiaru nadanego z zewnątrz.
## Zasady zakładania są w Equipment; tu tylko wyświetlanie i wejście.

const LIST_SIZE := Vector2(204, 100)
const LIST_Y := 30.0
const INFO_HEIGHT := 50.0
const MARGIN := 12.0
const PADDING := Vector2(12, 8)
const LINE_HEIGHT := UiStyle.LINE_HEIGHT
const CURSOR := "> "
const NO_CURSOR := "   "

var _battler: Battler
var _inventory: Inventory
var _show_points: bool
var _choosing := false  ## otwarta lista broni
var _cursor := MenuCursor.new()
var _choices: Array[Item] = []

var _stats: Label
var _points: Label
var _weapon_row: Label
var _list_panel: Panel
var _list_rows: Array[Label] = []
var _info: Label


## `show_points`: czy pokazać punkty bloomu (poza walką).
func _init(battler: Battler, inventory: Inventory, show_points := false) -> void:
	_battler = battler
	_inventory = inventory
	_show_points = show_points


func _ready() -> void:
	_build()
	_refresh()


func handle(event: InputEvent) -> bool:
	if event.is_action_pressed("move_up") or event.is_action_pressed("ui_up"):
		_cursor.move(-1)
	elif event.is_action_pressed("move_down") or event.is_action_pressed("ui_down"):
		_cursor.move(1)
	elif event.is_action_pressed("ui_accept"):
		_confirm()
	elif _choosing and event.is_action_pressed("ui_cancel"):
		_choosing = false
	else:
		return false
	_refresh()
	return true


func is_busy() -> bool:
	return _choosing


func hint() -> String:
	return tr("EQUIP_HINT") if _choosing else tr("MENU_HINT_CHOOSE")


func _confirm() -> void:
	if not _choosing:
		_choosing = true
		_choices = _battler.equipment.weapon_choices(_inventory)
		_cursor.count = _choices.size()
		_cursor.index = 0
		return
	if _choices.is_empty():
		return
	var choice := _choices[_cursor.index]
	if choice:
		_battler.equipment.equip(choice, _inventory)
	else:
		_battler.equipment.unequip_weapon(_inventory)
	_choosing = false


func _refresh() -> void:
	var attack := _battler.attack_with(_battler.equipment.weapon)
	_stats.text = tr("EQUIP_STATS") % [_battler.display_name(), _battler.level, attack.x, attack.y]
	_points.text = tr("EQUIP_BLOOM") % _battler.skill_points
	var weapon := _battler.equipment.weapon
	_weapon_row.text = "%s%s %s" % [NO_CURSOR if _choosing else CURSOR, tr("EQUIP_WEAPON"), _item_name(weapon)]
	UiStyle.paint_choice(_weapon_row, not _choosing)
	_list_panel.visible = _choosing
	for i in _list_rows.size():
		var row := _list_rows[i]
		row.visible = _choosing and i < _choices.size()
		if row.visible:
			var active := i == _cursor.index
			row.text = (CURSOR if active else NO_CURSOR) + (_item_name(_choices[i]) if _choices[i] else tr("EQUIP_REMOVE"))
			UiStyle.paint_choice(row, active)
	_info.text = _info_text()
	(_info.get_parent() as Panel).visible = not _info.text.is_empty()


## Opis i podgląd ataku dla wskazanej rzeczy.
func _info_text() -> String:
	if not _choosing:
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
	_stats = _add_row(0)
	_points = _add_row(1)
	_points.visible = _show_points
	_weapon_row = _add_row(3)

	var info_panel := UiStyle.make_panel(Rect2(MARGIN, size.y - INFO_HEIGHT - 6, size.x - MARGIN * 2, INFO_HEIGHT))
	add_child(info_panel)
	_info = UiStyle.make_label("", UiStyle.COLOR_INK_NARRATION)
	_info.position = PADDING
	_info.size = info_panel.size - PADDING * 2
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_panel.add_child(_info)

	_list_panel = UiStyle.make_panel(Rect2(Vector2(size.x - LIST_SIZE.x - MARGIN, LIST_Y), LIST_SIZE))
	add_child(_list_panel)
	var max_rows := int((LIST_SIZE.y - PADDING.y * 2) / LINE_HEIGHT)
	for i in max_rows:
		var row := UiStyle.make_label("")
		row.position = PADDING + Vector2(0, LINE_HEIGHT * i)
		_list_panel.add_child(row)
		_list_rows.append(row)


func _add_row(line: float) -> Label:
	var label := UiStyle.make_label("")
	label.position = Vector2(MARGIN, 4 + LINE_HEIGHT * line)
	add_child(label)
	return label
