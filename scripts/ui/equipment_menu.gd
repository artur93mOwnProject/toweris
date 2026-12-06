class_name EquipmentMenu
extends CanvasLayer
## Ekran ekwipunku (Esc na mapie): statystyki postaci, założona broń i wybór broni z plecaka
## z podglądem ataku, a poza walką także umiejętności przygotowane do walki (SkillPreparePanel)
## i kwiat umiejętności z rangami (SkillTreeMenu). Enter = wybierz, Esc = wróć / zamknij. Zatrzymuje świat, dopóki jest otwarty.
## Zasady zakładania są w Equipment; tu tylko wyświetlanie i wejście.

signal closed

enum Mode { SLOTS, CHOOSE, SKILLS }
enum Slot { WEAPON, SKILLS, BLOOM }  ## wiersze ekranu głównego

const LAYER := 50
const PANEL := Rect2(40, 20, 400, 230)
const LIST_PANEL := Rect2(220, 84, 204, 100)
const SKILLS_PANEL := Rect2(220, 56, 204, 128)  ## 8 wierszy umiejętności
const INFO_PANEL := Rect2(52, 190, 376, 50)  ## wewnątrz głównego okna, nad dolną łodyżką ramki
const PADDING := Vector2(12, 8)
const LINE_HEIGHT := 14.0
const CURSOR := "> "
const NO_CURSOR := "   "

var _battler: Battler
var _inventory: Inventory
var _can_prepare := true
var _mode := Mode.SLOTS
var _cursor := MenuCursor.new()
var _choices: Array[Item] = []

var _stats: Label
var _weapon_row: Label
var _skills_row: Label
var _bloom_row: Label
var _skills_panel: SkillPreparePanel
var _list_panel: Panel
var _list_rows: Array[Label] = []
var _info: Label
var _hint: Label


## Pokazuje menu dla postaci `battler` i plecaka `inventory`; `closed` po zamknięciu. `can_prepare`:
## czy da się zmieniać przygotowane umiejętności (w walce nie).
func open(battler: Battler, inventory: Inventory, can_prepare := true) -> void:
	_battler = battler
	_inventory = inventory
	_can_prepare = can_prepare
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("move_up") or event.is_action_pressed("ui_up"):
		_move(-1)
	elif event.is_action_pressed("move_down") or event.is_action_pressed("ui_down"):
		_move(1)
	elif event.is_action_pressed("ui_accept"):
		_confirm()
	elif event.is_action_pressed("ui_cancel"):
		_back()
	else:
		return
	get_viewport().set_input_as_handled()
	if is_inside_tree():
		_refresh()


func _move(step: int) -> void:
	if _mode == Mode.SKILLS:
		_skills_panel.move(step)
	else:
		_cursor.move(step)


func _confirm() -> void:
	if _mode == Mode.SKILLS:
		_skills_panel.toggle()
	elif _mode == Mode.SLOTS and _cursor.index == Slot.SKILLS:
		_mode = Mode.SKILLS
		_skills_panel.open(_battler)
	elif _mode == Mode.SLOTS and _cursor.index == Slot.BLOOM:
		_open_tree()
	elif _mode == Mode.SLOTS:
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
	if _mode != Mode.SLOTS:
		_cursor.count = _slot_count()
		_cursor.index = Slot.SKILLS if _mode == Mode.SKILLS else Slot.WEAPON
		_mode = Mode.SLOTS
		_skills_panel.hide()
		return
	closed.emit()
	queue_free()


func _refresh() -> void:
	var attack := _battler.attack_with(_battler.equipment.weapon)
	_stats.text = tr("EQUIP_STATS") % [_battler.display_name(), _battler.level, attack.x, attack.y]
	var weapon := _battler.equipment.weapon
	_weapon_row.text = "%s%s %s" % [CURSOR if _mode == Mode.SLOTS else NO_CURSOR, tr("EQUIP_WEAPON"), _item_name(weapon)]
	UiStyle.paint_choice(_weapon_row, _mode == Mode.SLOTS and _cursor.index == Slot.WEAPON)
	var skills := _battler.skills
	_skills_row.visible = _can_prepare
	_skills_row.text = "%s%s" % [CURSOR if _mode == Mode.SLOTS and _cursor.index == Slot.SKILLS else NO_CURSOR,
			tr("EQUIP_SKILLS") % [skills.prepared.size(), SkillLoadout.MAX]]
	UiStyle.paint_choice(_skills_row, _mode == Mode.SKILLS or (_mode == Mode.SLOTS and _cursor.index == Slot.SKILLS))
	_bloom_row.visible = _can_prepare
	_bloom_row.text = "%s%s" % [CURSOR if _mode == Mode.SLOTS and _cursor.index == Slot.BLOOM else NO_CURSOR,
			tr("EQUIP_BLOOM") % _battler.skill_points]
	UiStyle.paint_choice(_bloom_row, _mode == Mode.SLOTS and _cursor.index == Slot.BLOOM)
	_list_panel.visible = _mode == Mode.CHOOSE
	for i in _list_rows.size():
		var row := _list_rows[i]
		row.visible = _mode == Mode.CHOOSE and i < _choices.size()
		if row.visible:
			var active := i == _cursor.index
			row.text = (CURSOR if active else NO_CURSOR) + (_item_name(_choices[i]) if _choices[i] else tr("EQUIP_REMOVE"))
			UiStyle.paint_choice(row, active)
	_info.text = _info_text()


## Opis i podgląd ataku dla wskazanej rzeczy.
func _info_text() -> String:
	if _mode == Mode.SKILLS:
		return _skills_panel.info_text()
	if _mode == Mode.SLOTS and _cursor.index == Slot.SKILLS:
		return tr("EQUIP_SKILLS_INFO") % SkillLoadout.PER_PETAL
	if _mode == Mode.SLOTS and _cursor.index == Slot.BLOOM:
		return tr("EQUIP_BLOOM_INFO")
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
	var main := UiStyle.make_panel(PANEL, true)
	add_child(main)
	var title := UiStyle.make_label(tr("EQUIP_TITLE"), UiStyle.COLOR_INK_HIGHLIGHT)
	title.position = PADDING
	main.add_child(title)
	_stats = UiStyle.make_label("")
	_stats.position = PADDING + Vector2(0, LINE_HEIGHT * 1.5)
	main.add_child(_stats)
	_weapon_row = UiStyle.make_label("")
	_weapon_row.position = PADDING + Vector2(0, LINE_HEIGHT * 3.5)
	main.add_child(_weapon_row)
	_skills_row = UiStyle.make_label("")
	_skills_row.position = PADDING + Vector2(0, LINE_HEIGHT * 4.5)
	main.add_child(_skills_row)
	_bloom_row = UiStyle.make_label("")
	_bloom_row.position = PADDING + Vector2(0, LINE_HEIGHT * 5.5)
	main.add_child(_bloom_row)
	_hint = UiStyle.make_label(tr("EQUIP_HINT"), UiStyle.COLOR_INK_DISABLED)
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

	_skills_panel = SkillPreparePanel.new(SKILLS_PANEL)
	add_child(_skills_panel)

	var info_panel := UiStyle.make_panel(INFO_PANEL)
	add_child(info_panel)
	_info = UiStyle.make_label("", UiStyle.COLOR_INK_NARRATION)
	_info.position = PADDING
	_info.size = INFO_PANEL.size - PADDING * 2
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_panel.add_child(_info)
	_cursor.count = _slot_count()


## Kwiat umiejętności nad ekranem ekwipunku; ten ekran czeka, aż kwiat się zamknie.
func _open_tree() -> void:
	var menu := SkillTreeMenu.new()
	add_child(menu)
	menu.open(_battler)
	set_process_unhandled_input(false)
	await menu.closed
	set_process_unhandled_input(true)
	_refresh()


## Wiersze ekranu głównego: broń, a poza walką też umiejętności i kwiat.
func _slot_count() -> int:
	return Slot.size() if _can_prepare else 1
