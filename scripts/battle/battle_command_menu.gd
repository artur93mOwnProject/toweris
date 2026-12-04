class_name BattleCommandMenu
extends Control
## Menu komend w walce: Attack, Skill (gdy postać zna umiejętności: lista z kosztem SP i opisem
## u góry ekranu) i Equip (zmiana broni; obsługuje ją Battle). Strzałki = wybór, Enter = zatwierdź,
## Esc = wróć do komend. Wynik: sygnał `chosen` z kluczem komendy (CMD_*) i umiejętnością (tylko Skill).
## Zasady użycia umiejętności są w Battler/SkillCheck.

signal chosen(command: String, skill: Skill)

enum Mode { CLOSED, COMMANDS, SKILLS }

const CMD_ATTACK := "CMD_ATTACK"  ## klucze z locale/translations.csv
const CMD_SKILL := "CMD_SKILL"
const CMD_EQUIP := "CMD_EQUIP"
const MISSING_TEXT := {
	SkillCheck.Missing.SP: "SKILL_NOT_ENOUGH_SP",
	SkillCheck.Missing.WEAPON: "SKILL_NEEDS_BLADE",
}
const ROW_HEIGHT := 16.0
const PADDING := Vector2(8, 4)
const CURSOR := "> "
const NO_CURSOR := "  "

var _member: Battler
var _mode := Mode.CLOSED
var _commands: Array[String] = []
var _cursor := MenuCursor.new()

var _command_panel: Panel
var _command_rows: Array[Label] = []
var _skill_panel: Panel
var _skill_rows: Array[Label] = []
var _cost_rows: Array[Label] = []
var _info_panel: Panel
var _info: Label


## Komendy dostępne dla postaci (klucze tłumaczeń); `can_equip` = walka ma dostęp do plecaka.
static func commands_for(member: Battler, can_equip: bool) -> Array[String]:
	var commands: Array[String] = [CMD_ATTACK]
	if not member.skills.is_empty():
		commands.append(CMD_SKILL)
	if can_equip:
		commands.append(CMD_EQUIP)
	return commands


## Buduje okienka: komendy w `command_rect`, lista umiejętności w `skill_rect`, opis w `info_rect`.
func build(command_rect: Rect2, skill_rect: Rect2, info_rect: Rect2, max_skills: int) -> void:
	_command_panel = _panel(command_rect)
	for i in 3:  # Attack, Skill, Equip
		_command_rows.append(_row(_command_panel, i))
	_skill_panel = _panel(skill_rect)
	for i in max_skills:
		_skill_rows.append(_row(_skill_panel, i))
		var cost := _row(_skill_panel, i)
		cost.size.x = skill_rect.size.x - PADDING.x * 2.0
		cost.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_cost_rows.append(cost)
	_info_panel = _panel(info_rect)
	_info = UiStyle.make_label("")
	_info.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_info.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_info_panel.add_child(_info)
	_set_mode(Mode.CLOSED)


## Pokazuje komendy dla `member` z kursorem na `command` (pusta = pierwsza); wynik: sygnał `chosen`.
func open(member: Battler, can_equip: bool, command := "") -> void:
	_member = member
	_commands = commands_for(member, can_equip)
	_set_mode(Mode.COMMANDS, _commands.find(command))


## Czy menu czeka na wybór komendy (np. dla automatycznego testu gry).
func is_choosing_command() -> bool:
	return _mode == Mode.COMMANDS


## Czy wybierająca postać może teraz użyć którejś umiejętności.
func has_usable_skill() -> bool:
	return _member != null and _member.skills.any(_member.can_use)


func _unhandled_input(event: InputEvent) -> void:
	if _mode == Mode.CLOSED:
		return
	if event.is_action_pressed("move_up") or event.is_action_pressed("ui_up"):
		_cursor.move(-1)
	elif event.is_action_pressed("move_down") or event.is_action_pressed("ui_down"):
		_cursor.move(1)
	elif event.is_action_pressed("ui_accept"):
		_confirm()
	elif event.is_action_pressed("ui_cancel"):
		if _mode == Mode.SKILLS:
			_set_mode(Mode.COMMANDS, _commands.find(CMD_SKILL))
	else:
		return
	get_viewport().set_input_as_handled()
	_refresh()


func _confirm() -> void:
	if _mode == Mode.COMMANDS:
		var command := _commands[_cursor.index]
		if command == CMD_SKILL:
			_set_mode(Mode.SKILLS)
		else:
			_finish(command, null)
	elif _mode == Mode.SKILLS:
		var skill := _member.skills[_cursor.index]
		if _member.can_use(skill):
			_finish(CMD_SKILL, skill)


func _finish(command: String, skill: Skill) -> void:
	_set_mode(Mode.CLOSED)
	chosen.emit(command, skill)


func _set_mode(mode: Mode, index := 0) -> void:
	_mode = mode
	_cursor.count = _commands.size() if mode == Mode.COMMANDS else (_member.skills.size() if _member else 0)
	_cursor.index = maxi(index, 0)
	_refresh()


func _refresh() -> void:
	_command_panel.visible = _mode != Mode.CLOSED
	_skill_panel.visible = _mode == Mode.SKILLS
	_info_panel.visible = _mode == Mode.SKILLS
	for i in _command_rows.size():
		var row := _command_rows[i]
		row.visible = i < _commands.size()
		if row.visible:
			var active := _mode == Mode.COMMANDS and i == _cursor.index
			_show(row, tr(_commands[i]), active, true)
	if _mode != Mode.SKILLS:
		return
	for i in _skill_rows.size():
		var shown := i < _member.skills.size()
		_skill_rows[i].visible = shown
		_cost_rows[i].visible = shown
		if shown:
			var skill := _member.skills[i]
			var usable := _member.can_use(skill)
			_show(_skill_rows[i], tr(skill.display_name), i == _cursor.index, usable)
			_cost_rows[i].text = tr("SKILL_COST") % skill.sp_cost
			_cost_rows[i].add_theme_color_override("font_color", UiStyle.COLOR_TEXT if usable else UiStyle.COLOR_DISABLED)
	_info.text = _info_text(_member.skills[_cursor.index])


func _info_text(skill: Skill) -> String:
	var missing := _member.missing_for(skill)
	return tr(MISSING_TEXT[missing]) if MISSING_TEXT.has(missing) else tr(skill.description)


func _show(row: Label, text: String, active: bool, usable: bool) -> void:
	row.text = (CURSOR if active else NO_CURSOR) + text
	var color := UiStyle.COLOR_HIGHLIGHT if active else UiStyle.COLOR_TEXT
	row.add_theme_color_override("font_color", color if usable else UiStyle.COLOR_DISABLED)


func _panel(rect: Rect2) -> Panel:
	var panel := UiStyle.make_panel(rect)
	add_child(panel)
	return panel


func _row(panel: Panel, index: int) -> Label:
	var row := UiStyle.make_label("")
	row.position = PADDING + Vector2(0, index * ROW_HEIGHT)
	panel.add_child(row)
	return row
