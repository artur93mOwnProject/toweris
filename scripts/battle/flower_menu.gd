class_name FlowerMenu
extends Control
## Menu walki jako kwiat wokół bohatera: pięć płatków (Petal) i pąk z ekwipunkiem u dołu, między dolnymi
## płatkami (środek zostaje pusty, żeby bohater był widoczny jako serce kwiatu).
## Płatek, który rozkwitł, ma swój kolor; pozostałe to zamknięte pąki. Strzałki obracają wybór po kwiecie,
## Enter na płatku pokazuje jego działania (w Ostrzu: Attack i umiejętności), Esc wraca do kwiatu.
## Wynik jak w dawnym menu komend: sygnał `chosen` z kluczem komendy (CMD_*) i umiejętnością.
## Co jest w płatkach, liczy FlowerChoices; zasady użycia umiejętności są w Battler/SkillCheck.

signal chosen(command: String, skill: Skill)

enum Mode { CLOSED, PETALS, ACTIONS }

const CMD_ATTACK := "CMD_ATTACK"  ## klucze z locale/translations.csv
const CMD_SKILL := "CMD_SKILL"
const CMD_EQUIP := "CMD_EQUIP"
const MISSING_TEXT := {
	SkillCheck.Missing.SP: "SKILL_NOT_ENOUGH_SP",
	SkillCheck.Missing.WEAPON: "SKILL_NEEDS_BLADE",
}
const PETAL := preload("res://assets/ui/flower/petal.png")
const BUD := preload("res://assets/ui/flower/bud.png")
const CENTER := preload("res://assets/ui/flower/center.png")
const SELECT := preload("res://assets/ui/flower/select.png")
const RADIUS := 22.0  ## odległość płatków od środka kwiatu (piksele)
const POP := 3.0  ## wybrany płatek wysuwa się tyle pikseli na zewnątrz
const BUD_DROP := 30.0  ## pąk ekwipunku tyle pikseli pod środkiem: pod paskami HP/SP bohatera
const NAME_GAP := 40  ## podpis płatka tyle pikseli pod środkiem kwiatu
const ROW_HEIGHT := 16.0
const LIST_WIDTH := 112.0
const PADDING := Vector2(8, 4)
const CURSOR := "> "
const NO_CURSOR := "  "
const INFO_RECT := Rect2(8, 6, 464, 22)

var _member: Battler
var _can_equip := false
var _mode := Mode.CLOSED
var _slots: Array[int] = []
var _actions: Array[Skill] = []
var _slot_cursor := MenuCursor.new()
var _action_cursor := MenuCursor.new()
var _center := Vector2.ZERO

var _flower: Control
var _petals := {}  # slot -> TextureRect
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
	for kind in Petal.ORDER:
		_petals[kind] = _texture(_flower, PETAL)
	_petals[FlowerChoices.BUD] = _texture(_flower, CENTER)
	_ring = _texture(_flower, SELECT)
	_name = UiStyle.make_label("")
	UiStyle.add_outline(_name)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.size.x = 120
	_flower.add_child(_name)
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


## Kwiat rozkwita wokół punktu `screen_center` (środek bohatera na ekranie).
func place(screen_center: Vector2) -> void:
	_center = screen_center.round()


## Pokazuje kwiat dla `member` z wyborem na komendzie `command` (pusta = Ostrze); wynik: sygnał `chosen`.
func open(member: Battler, can_equip: bool, command := "") -> void:
	_member = member
	_can_equip = can_equip
	_slots = FlowerChoices.slots(can_equip)
	_slot_cursor.count = _slots.size()
	_slot_cursor.index = _slots.find(FlowerChoices.BUD) if command == CMD_EQUIP else 0
	_set_mode(Mode.PETALS)


## Czy kwiat czeka na wybór płatka (np. dla automatycznego testu gry).
func is_choosing_command() -> bool:
	return _mode == Mode.PETALS


## Czy wybierająca postać może teraz użyć którejś umiejętności.
func has_usable_skill() -> bool:
	return _member != null and _member.skills.any(_member.can_use)


func _unhandled_input(event: InputEvent) -> void:
	if _mode == Mode.CLOSED:
		return
	var cursor := _slot_cursor if _mode == Mode.PETALS else _action_cursor
	if _pressed(event, ["move_up", "ui_up", "move_left", "ui_left"]):
		cursor.move(-1)
	elif _pressed(event, ["move_down", "ui_down", "move_right", "ui_right"]):
		cursor.move(1)
	elif event.is_action_pressed("ui_accept"):
		_confirm()
	elif event.is_action_pressed("ui_cancel"):
		if _mode == Mode.ACTIONS:
			_set_mode(Mode.PETALS)
	else:
		return
	get_viewport().set_input_as_handled()
	_refresh()


func _confirm() -> void:
	if _mode == Mode.PETALS:
		var slot := _slots[_slot_cursor.index]
		if slot == FlowerChoices.BUD:
			_finish(CMD_EQUIP, null)
		elif FlowerChoices.is_open(slot, _member):
			_actions = FlowerChoices.actions(slot as Petal.Kind, _member)
			_action_cursor.count = _actions.size()
			_action_cursor.index = 0
			_set_mode(Mode.ACTIONS)
	elif _mode == Mode.ACTIONS:
		var skill := _actions[_action_cursor.index]
		if skill == null:
			_finish(CMD_ATTACK, null)
		elif _member.can_use(skill):
			_finish(CMD_SKILL, skill)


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
	else:
		var slot := _slots[_slot_cursor.index]
		if slot != FlowerChoices.BUD and not FlowerChoices.is_open(slot, _member):
			_show_info(tr("PETAL_CLOSED"))


## Płatki na pięciokącie wokół środka (od góry, zgodnie z ruchem wskazówek zegara), pąk u dołu w szczelinie.
func _layout_flower() -> void:
	var selected := _slots[_slot_cursor.index]
	for i in Petal.ORDER.size():
		var kind: Petal.Kind = Petal.ORDER[i]
		var petal: TextureRect = _petals[kind]
		var open := FlowerChoices.is_open(kind, _member)
		petal.texture = PETAL if open else BUD
		petal.modulate = Petal.COLORS[kind] if open else Color.WHITE
		var dir := Vector2.UP.rotated(TAU * i / Petal.ORDER.size())
		var distance := RADIUS + (POP if kind == selected and _mode == Mode.PETALS else 0.0)
		_put(petal, _center + dir * distance)
	var bud: TextureRect = _petals[FlowerChoices.BUD]
	bud.visible = _can_equip
	_put(bud, _center + Vector2.DOWN * BUD_DROP)
	_ring.visible = _mode == Mode.PETALS
	_put(_ring, _petals[selected].position + _petals[selected].size / 2.0)
	_name.text = tr(CMD_EQUIP) if selected == FlowerChoices.BUD else tr(Petal.NAMES[selected])
	_name.position = (_center + Vector2(-_name.size.x / 2.0, NAME_GAP)).round()


## Lista działań płatka obok kwiatu (po stronie, gdzie jest więcej miejsca), opis u góry.
func _refresh_actions() -> void:
	while _rows.size() < _actions.size():
		_rows.append(_row(_rows.size(), HORIZONTAL_ALIGNMENT_LEFT))
		_costs.append(_row(_costs.size(), HORIZONTAL_ALIGNMENT_RIGHT))  # koszt SP przy prawej krawędzi
	var height := _actions.size() * ROW_HEIGHT + PADDING.y * 2
	var left_side := _center.x > get_viewport_rect().size.x / 2.0
	var x := _center.x - RADIUS - 12 - LIST_WIDTH if left_side else _center.x + RADIUS + 12
	_list_panel.position = Vector2(x, _center.y - height / 2.0).round()
	_list_panel.size = Vector2(LIST_WIDTH, height)
	for i in _rows.size():
		var shown := i < _actions.size()
		_rows[i].visible = shown
		_costs[i].visible = shown
		if not shown:
			continue
		var skill := _actions[i]
		var usable := skill == null or _member.can_use(skill)
		var text := tr(CMD_ATTACK) if skill == null else tr(skill.display_name)
		_rows[i].text = (CURSOR if i == _action_cursor.index else NO_CURSOR) + text
		_paint(_rows[i], i == _action_cursor.index, usable)
		_costs[i].text = "" if skill == null else tr("SKILL_COST") % skill.sp_cost
		_paint(_costs[i], false, usable)
	var current := _actions[_action_cursor.index]
	if current:
		var missing := _member.missing_for(current)
		_show_info(tr(MISSING_TEXT[missing]) if MISSING_TEXT.has(missing) else tr(current.description))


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
