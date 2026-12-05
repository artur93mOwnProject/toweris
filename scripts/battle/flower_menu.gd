class_name FlowerMenu
extends Control
## Menu walki: duży kwiat na dole ekranu. Pięć płatków to komendy (BattleCommand): Atak, Umiejętności,
## Obrona, Przedmioty, Ucieczka. Umiejętności otwierają drugi kwiat z płatkami umiejętności (Petal),
## a płatek umiejętności listę jego ciosów obok kwiatu. Komenda bez wyboru to zamknięty pąk.
## Strzałki obracają cały kwiat, tak że wybrany płatek jest zawsze na górze (pod złotym pierścieniem);
## Enter wybiera, Esc wraca poziom wyżej.
## Wynik: sygnał `chosen` z kluczem komendy (CMD_*) i umiejętnością (tylko przy CMD_SKILL).
## Co jest dostępne, liczy FlowerChoices; zasady użycia umiejętności są w Battler/SkillCheck.

signal chosen(command: String, skill: Skill)

enum Mode { CLOSED, COMMANDS, PETALS, ACTIONS }

const CMD_ATTACK := "CMD_ATTACK"  ## klucze z locale/translations.csv
const CMD_SKILL := "CMD_SKILL"
const CMD_DEFEND := "CMD_DEFEND"
const CMD_EQUIP := "CMD_EQUIP"
const CMD_FLEE := "CMD_FLEE"
const COMMAND_KEYS := {
	BattleCommand.Kind.ATTACK: CMD_ATTACK,
	BattleCommand.Kind.DEFEND: CMD_DEFEND,
	BattleCommand.Kind.ITEMS: CMD_EQUIP,
	BattleCommand.Kind.FLEE: CMD_FLEE,
}
const MISSING_TEXT := {
	SkillCheck.Missing.SP: "SKILL_NOT_ENOUGH_SP",
	SkillCheck.Missing.WEAPON: "SKILL_NEEDS_BLADE",
}
const PETAL := preload("res://assets/ui/flower/petal_big.png")
const BUD := preload("res://assets/ui/flower/bud_big.png")
const SELECT := preload("res://assets/ui/flower/select_big.png")
const COMMAND_ICONS := {
	BattleCommand.Kind.ATTACK: preload("res://assets/ui/flower/icon_sword.png"),
	BattleCommand.Kind.SKILLS: preload("res://assets/ui/flower/icon_star.png"),
	BattleCommand.Kind.DEFEND: preload("res://assets/ui/flower/icon_shield.png"),
	BattleCommand.Kind.ITEMS: preload("res://assets/ui/flower/icon_bag.png"),
	BattleCommand.Kind.FLEE: preload("res://assets/ui/flower/icon_flee.png"),
}
const PETAL_ICONS := {
	Petal.Kind.BLADE: preload("res://assets/ui/flower/icon_sword.png"),
	Petal.Kind.SHIELD: preload("res://assets/ui/flower/icon_shield.png"),
	Petal.Kind.ELEMENT: preload("res://assets/ui/flower/icon_flame.png"),
	Petal.Kind.SOURCE: preload("res://assets/ui/flower/icon_drop.png"),
	Petal.Kind.WIND: preload("res://assets/ui/flower/icon_wind.png"),
}
const CENTER := Vector2(240, 232)  ## środek kwiatu na ekranie (dół, środek)
const RADIUS := 30.0  ## odległość płatków od środka kwiatu
const POP := 4.0  ## płatek na górze wysuwa się tyle pikseli na zewnątrz
const TURN_TIME := 0.15  ## obrót kwiatu o jeden płatek (sekundy)
const NAME_RISE := 60  ## podpis wybranego płatka tyle pikseli nad środkiem kwiatu
const CLOSED_ICON := Color(1, 1, 1, 0.35)  ## ikona na zamkniętym pąku
const ROW_HEIGHT := 16.0
const LIST_WIDTH := 124.0
const LIST_GAP := 50.0  ## lista ciosów tyle pikseli w lewo od środka kwiatu
const PADDING := Vector2(8, 4)
const CURSOR := "> "
const NO_CURSOR := "  "
const INFO_RECT := Rect2(100, 30, 280, 22)

var _member: Battler
var _can_equip := false
var _can_flee := false
var _mode := Mode.CLOSED
var _command_cursor := MenuCursor.new()
var _petal_cursor := MenuCursor.new()
var _action_cursor := MenuCursor.new()
var _actions: Array[Skill] = []
var _turn := 0.0  # obrót kwiatu w płatkach: płatek o tym numerze jest na górze (ułamek w trakcie obrotu)
var _turn_tween: Tween

var _flower: Control
var _petals: Array[TextureRect] = []
var _icons: Array[TextureRect] = []
var _ring: TextureRect
var _name: Label
var _list_panel: Panel
var _rows: Array[Label] = []
var _costs: Array[Label] = []
var _info_panel: Panel
var _info: Label


func _ready() -> void:
	_flower = Control.new()
	add_child(_flower)
	for i in BattleCommand.ORDER.size():
		_petals.append(_texture(_flower, PETAL))
		_icons.append(_texture(_flower, COMMAND_ICONS[BattleCommand.ORDER[i]]))
	_ring = _texture(_flower, SELECT)
	_name = UiStyle.make_label("")
	UiStyle.add_outline(_name)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.size.x = 160
	_flower.add_child(_name)
	_command_cursor.count = BattleCommand.ORDER.size()
	_petal_cursor.count = Petal.ORDER.size()
	_list_panel = UiStyle.make_panel(Rect2(0, 0, LIST_WIDTH, ROW_HEIGHT + PADDING.y * 2))
	add_child(_list_panel)
	_info_panel = UiStyle.make_panel(INFO_RECT)
	add_child(_info_panel)
	_info = UiStyle.make_label("")
	_info.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_info.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_info_panel.add_child(_info)
	_set_mode(Mode.CLOSED)


## Pokazuje kwiat dla `member` z wyborem na komendzie `command` (pusta = Atak); wynik: sygnał `chosen`.
func open(member: Battler, can_equip: bool, can_flee: bool, command := "") -> void:
	_member = member
	_can_equip = can_equip
	_can_flee = can_flee
	var kind: Variant = COMMAND_KEYS.find_key(command)
	_command_cursor.index = BattleCommand.ORDER.find(kind) if kind != null else 0
	_turn = _command_cursor.index
	_set_mode(Mode.COMMANDS)


## Czy kwiat czeka na wybór komendy (np. dla automatycznego testu gry).
func is_choosing_command() -> bool:
	return _mode == Mode.COMMANDS


## Czy wybierająca postać może teraz użyć którejś umiejętności.
func has_usable_skill() -> bool:
	return _member != null and _member.skills.any(_member.can_use)


func _unhandled_input(event: InputEvent) -> void:
	if _mode == Mode.CLOSED:
		return
	var cursor: MenuCursor = {Mode.COMMANDS: _command_cursor, Mode.PETALS: _petal_cursor}.get(_mode, _action_cursor)
	if _pressed(event, ["move_up", "ui_up", "move_left", "ui_left"]):
		_step(cursor, -1)
	elif _pressed(event, ["move_down", "ui_down", "move_right", "ui_right"]):
		_step(cursor, 1)
	elif event.is_action_pressed("ui_accept"):
		_confirm()
	elif event.is_action_pressed("ui_cancel"):
		if _mode == Mode.ACTIONS:
			_set_mode(Mode.PETALS)
		elif _mode == Mode.PETALS:
			_turn = _command_cursor.index
			_set_mode(Mode.COMMANDS)
	else:
		return
	get_viewport().set_input_as_handled()
	_refresh()


func _confirm() -> void:
	match _mode:
		Mode.COMMANDS:
			var command := _current_command()
			if not _command_open(command):
				return
			if command == BattleCommand.Kind.SKILLS:
				_petal_cursor.index = Petal.ORDER.find(FlowerChoices.first_open(_member))
				_turn = _petal_cursor.index
				_set_mode(Mode.PETALS)
			else:
				_finish(COMMAND_KEYS[command], null)
		Mode.PETALS:
			var petal := _current_petal()
			if FlowerChoices.is_open(petal, _member):
				_actions = FlowerChoices.actions(petal, _member)
				_action_cursor.count = _actions.size()
				_action_cursor.index = 0
				_set_mode(Mode.ACTIONS)
		Mode.ACTIONS:
			var skill := _actions[_action_cursor.index]
			if _member.can_use(skill):
				_finish(CMD_SKILL, skill)


## Przesuwa wybór o `delta`; na kwiecie płynnie go obraca, aż nowy płatek stanie na górze.
func _step(cursor: MenuCursor, delta: int) -> void:
	cursor.move(delta)
	if _mode == Mode.ACTIONS:
		return
	if _turn_tween:
		_turn_tween.kill()
	_turn_tween = create_tween()
	_turn_tween.tween_method(_set_turn, _turn, roundf(_turn) + delta, TURN_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _set_turn(value: float) -> void:
	_turn = value
	_layout_flower()


func _finish(command: String, skill: Skill) -> void:
	_set_mode(Mode.CLOSED)
	chosen.emit(command, skill)


func _set_mode(mode: Mode) -> void:
	_mode = mode
	_refresh()


func _refresh() -> void:
	_flower.visible = _mode != Mode.CLOSED
	_list_panel.visible = _mode == Mode.ACTIONS
	_info_panel.visible = false
	if _mode == Mode.CLOSED:
		return
	_layout_flower()
	if _mode == Mode.ACTIONS:
		_refresh_actions()
	elif _mode == Mode.COMMANDS and not _command_open(_current_command()):
		_show_info(tr(BattleCommand.CLOSED_TEXT[_current_command()]))
	elif _mode == Mode.PETALS and not FlowerChoices.is_open(_current_petal(), _member):
		_show_info(tr("PETAL_CLOSED"))


## Płatki na pięciokącie wokół środka (zgodnie z ruchem wskazówek zegara), obrócone o `_turn`, tak że
## wybrany jest na górze: komendy albo, po wejściu w Umiejętności, płatki umiejętności. Zamknięty płatek
## to pąk z przygaszoną ikoną.
func _layout_flower() -> void:
	var on_commands := _mode == Mode.COMMANDS
	var selected := _command_cursor.index if on_commands else _petal_cursor.index
	for i in _petals.size():
		var open: bool
		var color: Color
		if on_commands:
			var command: BattleCommand.Kind = BattleCommand.ORDER[i]
			open = _command_open(command)
			color = BattleCommand.COLORS[command]
			_icons[i].texture = COMMAND_ICONS[command]
		else:
			var petal: Petal.Kind = Petal.ORDER[i]
			open = FlowerChoices.is_open(petal, _member)
			color = Petal.COLORS[petal]
			_icons[i].texture = PETAL_ICONS[petal]
		_petals[i].texture = PETAL if open else BUD
		_petals[i].modulate = color if open else Color.WHITE
		_icons[i].modulate = Color.WHITE if open else CLOSED_ICON
		var count := _petals.size()
		var from_top := wrapf(i - _turn, -count / 2.0, count / 2.0)  # 0 = na górze
		var dir := Vector2.UP.rotated(TAU * from_top / count)
		var pop := POP * clampf(1.0 - absf(from_top), 0.0, 1.0) if _mode != Mode.ACTIONS else 0.0
		_put(_petals[i], CENTER + dir * (RADIUS + pop))
		_put(_icons[i], CENTER + dir * (RADIUS + pop))
	_ring.visible = _mode != Mode.ACTIONS
	_put(_ring, CENTER + Vector2.UP * (RADIUS + POP))
	if on_commands:
		_name.text = tr(BattleCommand.NAMES[BattleCommand.ORDER[selected]])
	else:
		_name.text = "%s · %s" % [tr(BattleCommand.NAMES[BattleCommand.Kind.SKILLS]), tr(Petal.NAMES[Petal.ORDER[selected]])]
	_name.position = (CENTER + Vector2(-_name.size.x / 2.0, -NAME_RISE)).round()


## Lista ciosów płatka po lewej stronie kwiatu, opis u góry.
func _refresh_actions() -> void:
	while _rows.size() < _actions.size():
		_rows.append(_row(_rows.size(), HORIZONTAL_ALIGNMENT_LEFT))
		_costs.append(_row(_costs.size(), HORIZONTAL_ALIGNMENT_RIGHT))  # koszt SP przy prawej krawędzi
	var height := _actions.size() * ROW_HEIGHT + PADDING.y * 2
	var top := minf(CENTER.y - height / 2.0, get_viewport_rect().size.y - height - 4)
	_list_panel.position = Vector2(CENTER.x - LIST_GAP - LIST_WIDTH, top).round()
	_list_panel.size = Vector2(LIST_WIDTH, height)
	for i in _rows.size():
		var shown := i < _actions.size()
		_rows[i].visible = shown
		_costs[i].visible = shown
		if not shown:
			continue
		var skill := _actions[i]
		var usable := _member.can_use(skill)
		_rows[i].text = (CURSOR if i == _action_cursor.index else NO_CURSOR) + tr(skill.display_name)
		_paint(_rows[i], i == _action_cursor.index, usable)
		_costs[i].text = tr("SKILL_COST") % skill.sp_cost
		_paint(_costs[i], false, usable)
	var current := _actions[_action_cursor.index]
	var missing := _member.missing_for(current)
	_show_info(tr(MISSING_TEXT[missing]) if MISSING_TEXT.has(missing) else tr(current.description))


func _current_command() -> BattleCommand.Kind:
	return BattleCommand.ORDER[_command_cursor.index]


func _current_petal() -> Petal.Kind:
	return Petal.ORDER[_petal_cursor.index]


func _command_open(command: BattleCommand.Kind) -> bool:
	return FlowerChoices.is_command_open(command, _member, _can_equip, _can_flee)


func _show_info(text: String) -> void:
	_info.text = text
	_info_panel.visible = true


func _paint(label: Label, active: bool, usable: bool) -> void:
	var color := UiStyle.COLOR_HIGHLIGHT if active else UiStyle.COLOR_TEXT
	label.add_theme_color_override("font_color", color if usable else UiStyle.COLOR_DISABLED)


func _row(index: int, align: HorizontalAlignment) -> Label:
	var row := UiStyle.make_label("")
	row.position = PADDING + Vector2(0, index * ROW_HEIGHT)
	row.size.x = LIST_WIDTH - PADDING.x * 2
	row.horizontal_alignment = align
	_list_panel.add_child(row)
	return row


## Ustawia teksturę środkiem w punkcie `at` (całe piksele).
func _put(rect: TextureRect, at: Vector2) -> void:
	rect.position = (at - rect.size / 2.0).round()


func _texture(parent: Control, texture: Texture2D) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = texture
	rect.size = texture.get_size()
	parent.add_child(rect)
	return rect


static func _pressed(event: InputEvent, actions: Array[String]) -> bool:
	return actions.any(func(a: String) -> bool: return event.is_action_pressed(a))
