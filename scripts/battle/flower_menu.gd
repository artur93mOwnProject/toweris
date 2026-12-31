class_name FlowerMenu
extends Control
## Menu walki: duży kwiat na dole ekranu. Pięć płatków to komendy (BattleCommand): Atak, Umiejętności,
## Obrona, Przedmioty, Ucieczka. Umiejętności otwierają listę na papierze obok kwiatu, pogrupowaną po
## płatkach umiejętności (Petal, listek w kolorze płatka przed nazwą). Przedmioty otwierają listę rzeczy do
## użycia (BattleItemList). Komenda bez wyboru to przygaszony płatek.
## Płatki komend mają własne kształty i kolory (styl „Zielnik”, ikona w grafice) i stoją w równym odstępie
## od środka (FlowerLayout). Wybrany płatek ma złoty obrys (shader petal_outline).
## Strzałki obracają cały kwiat, tak że wybrany płatek jest zawsze na górze;
## Enter wybiera, Esc wraca poziom wyżej.
## Wynik: sygnał `chosen` z kluczem komendy (CMD_*) i wyborem: umiejętność (CMD_SKILL, CMD_CRUX),
## przedmiot (CMD_ITEMS) albo null.
## Co jest dostępne, liczy FlowerChoices; zasady użycia umiejętności są w Battler/SkillCheck.

signal chosen(command: String, pick: Resource)
## Kursor stanął na umiejętności z listy (null = lista zamknięta), np. żeby pokazać słabości potworów.
signal skill_hovered(skill: Skill)

enum Mode { CLOSED, COMMANDS, ACTIONS, ITEMS }

const CMD_ATTACK := "CMD_ATTACK"  ## klucze z locale/translations.csv
const CMD_SKILL := "CMD_SKILL"
const CMD_DEFEND := "CMD_DEFEND"
const CMD_EQUIP := "CMD_EQUIP"
const CMD_ITEMS := "CMD_ITEMS"
const CMD_FLEE := "CMD_FLEE"
const CMD_CRUX := "CMD_CRUX"  ## cios Crux: osobny przycisk, gdy pasek Crux jest pełny
const COMMAND_KEYS := {
	BattleCommand.Kind.ATTACK: CMD_ATTACK,
	BattleCommand.Kind.DEFEND: CMD_DEFEND,
	BattleCommand.Kind.ITEMS: CMD_ITEMS,
	BattleCommand.Kind.EQUIP: CMD_EQUIP,
}
const MISSING_TEXT := {
	SkillCheck.Missing.SP: "SKILL_NOT_ENOUGH_SP",
	SkillCheck.Missing.WEAPON: "SKILL_NEEDS_BLADE",
	SkillCheck.Missing.PARTNER: "SKILL_NEEDS_PARTNER",
	SkillCheck.Missing.PARTNER_SP: "SKILL_NEEDS_PARTNER_SP",
	SkillCheck.Missing.MARK: "SKILL_NEEDS_MARK",
}
const FLOWER_CENTER := preload("res://assets/ui/flower/flower_center.png")
const SELECTED := preload("res://data/materials/petal_selected.tres")
const CRUX_FILL := preload("res://data/materials/crux_fill.tres")  ## złoty środek: pasek Crux
const CRUX_HINT_SPOT := Vector2(8, 224)  ## napis „C: Crux” nad podpowiedzią ucieczki (FleeHint.SPOT), bez nachodzenia
const COMMAND_PETALS := {  ## płatki komend z ikoną w grafice
	BattleCommand.Kind.ATTACK: preload("res://assets/ui/flower/petal_attack.png"),
	BattleCommand.Kind.SKILLS: preload("res://assets/ui/flower/petal_skills.png"),
	BattleCommand.Kind.DEFEND: preload("res://assets/ui/flower/petal_defend.png"),
	BattleCommand.Kind.ITEMS: preload("res://assets/ui/flower/petal_items.png"),
	BattleCommand.Kind.EQUIP: preload("res://assets/ui/flower/petal_equip.png"),
}
const CENTER := Vector2(240, 217)  ## środek kwiatu na ekranie; najniższy płatek kończy się nad dolną krawędzią
const GAP := 2.0  ## odstęp brzegu każdego płatka od brzegu środka kwiatu (piksele, FlowerLayout)
const POP := 4.0  ## płatek na górze wysuwa się tyle pikseli na zewnątrz
const TURN_TIME := 0.15  ## obrót kwiatu o jeden płatek (sekundy)
const NAME_RISE := 68  ## podpis wybranego płatka tyle pikseli nad środkiem kwiatu
const CLOSED := Color(0.6, 0.6, 0.6, 0.55)  ## niedostępny płatek: przygaszony i półprzezroczysty
const ROW_HEIGHT := 18.0
const LIST_WIDTH := 134.0  ## najwęższa lista; dłuższa nazwa ją poszerza (list_width)
const LIST_MAX_WIDTH := 186.0  ## dalej lista wyszłaby za lewą krawędź ekranu
const COST_GAP := 8.0  ## najmniejszy odstęp nazwy od kosztu SP
const LIST_BOTTOM := 8.0  ## miejsce pod listą na strzałkę przewijania
const MAX_ROWS := 7  ## (nie wchodzi pod kartę SkillCard) tyle umiejętności widać naraz, reszta po przewinięciu (ListScroll)
const MARK_SPACE := 20.0  ## miejsce na ikonę umiejętności przed nazwą
const ELEMENT_GAP := 3.0  ## odstęp ikony żywiołu (ElementMark) od nazwy
const LIST_GAP := 50.0  ## lista ciosów tyle pikseli w lewo od środka kwiatu
const PADDING := Vector2(8, 4)

var extra_check := Callable()  ## (skill: Skill) -> SkillCheck.Missing: warunki poza samą postacią (BattleHud.extra_check)
var _member: Battler
var _inventory: Inventory
var _can_flee := false
var _mode := Mode.CLOSED
var _command_cursor := MenuCursor.new()
var _action_cursor := MenuCursor.new()
var _actions: Array[Skill] = []
var _turn := 0.0  # obrót kwiatu w płatkach: płatek o tym numerze jest na górze (ułamek w trakcie obrotu)
var _turn_tween: Tween
var _hovered: Skill  # umiejętność pod kursorem listy (skill_hovered), null poza listą

var _flower: Control
var _petals: Array[TextureRect] = []
var _shapes := {}  # Texture2D -> kształt (FlowerLayout.opaque_offsets), liczony raz na teksturę
var _name: Label
var _list_panel: Panel
var _rows: Array[Label] = []
var _costs: Array[Label] = []
var _marks: Array[TextureRect] = []  # ikony umiejętności
var _highlight: Panel
var _elements: Array[ElementMark] = []  # ikony żywiołu za nazwami
var _scroll := ListScroll.new(MAX_ROWS)
var _more_up: Polygon2D
var _more_down: Polygon2D
var _info: MessageBox
var _flee_hint: FleeHint
var _flee := FleeHold.new()
var _center: TextureRect
var _crux_hint: Label
var _card: SkillCard
var _item_list: BattleItemList


func _ready() -> void:
	_flower = Control.new()
	add_child(_flower)
	_center = _texture(_flower, FLOWER_CENTER)
	_center.material = CRUX_FILL.duplicate()  # własny `fill` (materiał z pliku jest wspólny)
	_put(_center, CENTER)
	for i in BattleCommand.ORDER.size():
		_petals.append(_texture(_flower, COMMAND_PETALS[BattleCommand.ORDER[i]]))
	_name = UiStyle.make_label("", UiStyle.COLOR_TEXT)
	UiStyle.add_outline(_name)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.size.x = 160
	_flower.add_child(_name)
	_command_cursor.count = BattleCommand.ORDER.size()
	_list_panel = UiStyle.make_panel(Rect2(0, 0, LIST_WIDTH, ROW_HEIGHT + PADDING.y * 2))
	add_child(_list_panel)
	_highlight = UiStyle.make_row_highlight(LIST_WIDTH)
	_list_panel.add_child(_highlight)
	_more_up = UiStyle.make_scroll_arrow(_list_panel, true)
	_more_down = UiStyle.make_scroll_arrow(_list_panel, false)
	_info = MessageBox.new()
	add_child(_info)
	_card = SkillCard.new()
	add_child(_card)
	_item_list = BattleItemList.new()
	add_child(_item_list)
	_flee_hint = FleeHint.new()
	add_child(_flee_hint)
	_crux_hint = UiStyle.make_label("", UiStyle.COLOR_HIGHLIGHT)
	UiStyle.add_outline(_crux_hint)
	_crux_hint.position = CRUX_HINT_SPOT
	add_child(_crux_hint)
	_set_mode(Mode.CLOSED)


## Pokazuje kwiat dla `member` z wyborem na komendzie `command` (pusta = Atak); wynik: sygnał `chosen`.
func open(member: Battler, inventory: Inventory, can_flee: bool, command := "") -> void:
	_member = member
	_inventory = inventory
	_can_flee = can_flee
	var kind: Variant = COMMAND_KEYS.find_key(command)
	_command_cursor.index = BattleCommand.ORDER.find(kind) if kind != null else 0
	_turn = _command_cursor.index
	_set_mode(Mode.COMMANDS)


## Czy kwiat czeka na wybór komendy (np. dla automatycznego testu gry).
func is_choosing_command() -> bool:
	return _mode == Mode.COMMANDS


## Miejsce na liście umiejętności pierwszego ciosu rozbijającego pancerz, którego wybierająca postać może
## teraz użyć (-1 = brak); dla automatycznego testu gry.
func guard_breaker_index() -> int:
	if _member == null:
		return -1
	return FlowerChoices.skills(_member).find_custom(
			func(skill: Skill) -> bool: return skill.breaks_guard and _member.can_use(skill))


## Ucieczka: oba przyciski ucieczki trzymane przez FleeHold.TIME, gdy kwiat czeka na komendę.
func _process(delta: float) -> void:
	if _mode != Mode.COMMANDS:
		return
	var held := Input.is_action_pressed("flee_left") and Input.is_action_pressed("flee_right")
	if not _can_flee:
		if held and not _info.visible:
			_show_info(tr("CMD_FLEE_BLOCKED"))
		return
	var done := _flee.update(held, SpeedRule.real_delta(delta))  # tempo gry nie skraca trzymania
	_flee_hint.progress = _flee.progress
	if done:
		_finish(CMD_FLEE, null)


func _unhandled_input(event: InputEvent) -> void:
	if _mode == Mode.CLOSED:
		return
	if _mode == Mode.COMMANDS and event.is_action_pressed("crux"):
		if _can_crux():
			Sound.play(&"confirm")
			_finish(CMD_CRUX, _member.stats.crux_skill)
		get_viewport().set_input_as_handled()
		return
	var step := MenuCursor.step_from(event)
	if step != 0:
		_step(step)
	elif event.is_action_pressed("ui_accept"):
		_confirm()
	elif event.is_action_pressed("ui_cancel"):
		if _mode != Mode.COMMANDS:
			_set_mode(Mode.COMMANDS)
	else:
		return
	Sound.menu(event)
	get_viewport().set_input_as_handled()
	_refresh()


func _confirm() -> void:
	match _mode:
		Mode.COMMANDS:
			var command := _current_command()
			if not _command_open(command):
				return
			if command == BattleCommand.Kind.SKILLS:
				_actions = FlowerChoices.skills(_member)
				_action_cursor.count = _actions.size()
				_action_cursor.index = 0
				_scroll.top = 0
				_set_mode(Mode.ACTIONS)
			elif command == BattleCommand.Kind.ITEMS:
				_item_list.open(_member, _inventory)
				_set_mode(Mode.ITEMS)
			else:
				_finish(COMMAND_KEYS[command], null)
		Mode.ACTIONS:
			var skill := _actions[_action_cursor.index]
			if _missing(skill) == SkillCheck.Missing.NONE:
				_finish(CMD_SKILL, skill)
		Mode.ITEMS:
			var item := _item_list.current()
			if ItemUse.can_use(item, _member):
				_finish(CMD_ITEMS, item)


## Przesuwa wybór o `delta`; na kwiecie płynnie go obraca, aż nowy płatek stanie na górze.
func _step(delta: int) -> void:
	match _mode:
		Mode.ACTIONS:
			_action_cursor.move(delta)
			return
		Mode.ITEMS:
			_item_list.move(delta)
			return
	_command_cursor.move(delta)
	if _turn_tween:
		_turn_tween.kill()
	_turn_tween = create_tween()
	_turn_tween.tween_method(_set_turn, _turn, roundf(_turn) + delta, TURN_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _set_turn(value: float) -> void:
	_turn = value
	_layout_flower()


func _finish(command: String, pick: Resource) -> void:
	_set_mode(Mode.CLOSED)
	chosen.emit(command, pick)


func _set_mode(mode: Mode) -> void:
	_mode = mode
	_refresh()


func _refresh() -> void:
	_flower.visible = _mode != Mode.CLOSED
	_list_panel.visible = _mode == Mode.ACTIONS
	_item_list.visible = _mode == Mode.ITEMS
	_info.hide()
	_card.hide()
	_flee_hint.visible = _mode == Mode.COMMANDS
	_crux_hint.text = ControlNames.fill(tr("BATTLE_CRUX_HINT"))
	_crux_hint.visible = _mode == Mode.COMMANDS and _can_crux()
	if _member:
		(_center.material as ShaderMaterial).set_shader_parameter("fill", _member.crux_fill())
	_flee_hint.blocked = not _can_flee
	_flee.reset()
	_flee_hint.progress = 0.0
	_hover(_actions[_action_cursor.index] if _mode == Mode.ACTIONS else null)
	if _mode == Mode.CLOSED:
		return
	_layout_flower()
	if _mode == Mode.ACTIONS:
		_refresh_actions()
	elif _mode == Mode.COMMANDS and not _command_open(_current_command()):
		_show_info(tr(BattleCommand.CLOSED_TEXT[_current_command()]))


## Płatki na pięciokącie wokół środka (zgodnie z ruchem wskazówek zegara), obrócone o `_turn`, tak że
## wybrana komenda jest na górze (przy otwartej liście jej płatek zostaje na górze). Niedostępny
## płatek jest przygaszony (CLOSED), ale zawsze widać wszystkie pięć.
func _layout_flower() -> void:
	var selected := _command_cursor.index
	for i in _petals.size():
		var command: BattleCommand.Kind = BattleCommand.ORDER[i]
		var open := _command_open(command)
		_petals[i].modulate = Color.WHITE if open else CLOSED
		_petals[i].material = SELECTED if i == selected else null
		var pop := POP if _mode == Mode.COMMANDS else 0.0
		_put(_petals[i], CENTER + petal_offset(_shape(_petals[i].texture), _shape(FLOWER_CENTER), i - _turn, pop))
	_name.text = tr(BattleCommand.NAMES[BattleCommand.ORDER[selected]])
	_name.position = (CENTER + Vector2(-_name.size.x / 2.0, -NAME_RISE)).round()


## Środek płatka o kształcie `petal` względem środka kwiatu; `from_top` to odległość od górnego płatka
## (0 = na górze, ułamek w trakcie obrotu), a płatek na górze wysuwa się o `pop` pikseli.
static func petal_offset(petal: PackedVector2Array, center: PackedVector2Array, from_top: float, pop: float) -> Vector2:
	var count := BattleCommand.ORDER.size()
	var turns := wrapf(from_top, -count / 2.0, count / 2.0)
	var dir := Vector2.UP.rotated(TAU * turns / count)
	return FlowerLayout.petal_offset(petal, center, dir, GAP) + dir * pop * clampf(1.0 - absf(turns), 0.0, 1.0)


## Szerokość listy, w której żadna nazwa z `skills` nie wchodzi na koszt SP.
static func list_width(skills: Array[Skill]) -> float:
	var width := LIST_WIDTH
	for skill in skills:
		var name_width := _text_width(TranslationServer.translate(skill.display_name))
		var cost_width := _text_width(TranslationServer.translate("SKILL_COST") % skill.sp_cost)
		width = maxf(width, PADDING.x * 2 + MARK_SPACE + name_width + element_space(skill) + COST_GAP + cost_width)
	return ceilf(width)


## Miejsce na ikonę żywiołu za nazwą umiejętności (0 = bez ikony).
static func element_space(skill: Skill) -> float:
	return ELEMENT_GAP + ElementMark.SIZE.x if ElementMark.SHAPES.has(skill.element) else 0.0


static func _text_width(text: String) -> float:
	return UiStyle.FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.FONT_SIZE).x


## Lista umiejętności (z ikonami) po lewej stronie kwiatu, karta wybranej (SkillCard) u góry; najwyżej MAX_ROWS wierszy,
## resztę przewija ListScroll, a strzałki na brzegach mówią, że jest więcej.
func _refresh_actions() -> void:
	var count := _scroll.shown(_actions.size())
	while _rows.size() < count:
		var mark := TextureRect.new()
		mark.position = PADDING + Vector2(0, _rows.size() * ROW_HEIGHT + 1.0)
		_list_panel.add_child(mark)
		_marks.append(mark)
		var element := ElementMark.new()
		element.position.y = mark.position.y + 2.0
		_list_panel.add_child(element)
		_elements.append(element)
		var row := _row(_rows.size(), HORIZONTAL_ALIGNMENT_LEFT)
		row.position.x += MARK_SPACE
		row.size.x -= MARK_SPACE
		_rows.append(row)
		_costs.append(_row(_costs.size(), HORIZONTAL_ALIGNMENT_RIGHT))  # koszt SP przy prawej krawędzi
	_scroll.follow(_action_cursor.index, _actions.size())
	var height := count * ROW_HEIGHT + PADDING.y * 2
	var top := minf(CENTER.y - height / 2.0, get_viewport_rect().size.y - height - LIST_BOTTOM)
	var width := list_width(_actions)
	_list_panel.position = Vector2(CENTER.x - LIST_GAP - width, top).round()
	_list_panel.size = Vector2(width, height)
	for i in _rows.size():
		_rows[i].size.x = width - PADDING.x * 2 - MARK_SPACE
		_costs[i].size.x = width - PADDING.x * 2
	_more_up.visible = _scroll.more_above()
	_more_down.visible = _scroll.more_below(_actions.size())
	_more_down.position.y = height
	for i in _rows.size():
		var shown := i < count
		_rows[i].visible = shown
		_marks[i].visible = shown
		_costs[i].visible = shown
		if not shown:
			_elements[i].hide()
			continue
		var index := _scroll.top + i
		var skill := _actions[index]
		_marks[i].texture = skill.icon
		var usable := _missing(skill) == SkillCheck.Missing.NONE
		_marks[i].modulate = Color.WHITE if usable else CLOSED
		if index == _action_cursor.index:
			_highlight.position = Vector2(2, PADDING.y + i * ROW_HEIGHT)
			_highlight.size.x = width - 4.0
		_rows[i].text = tr(skill.display_name)
		UiStyle.paint_choice(_rows[i], index == _action_cursor.index, usable)
		_elements[i].element = skill.element
		_elements[i].position.x = ceilf(_rows[i].position.x + _text_width(_rows[i].text) + ELEMENT_GAP)
		_costs[i].text = tr("SKILL_COST") % skill.sp_cost
		UiStyle.paint_choice(_costs[i], false, usable)
	var current := _actions[_action_cursor.index]
	var missing := _missing(current)
	_card.show_skill(current, _member, MISSING_TEXT.get(missing, ""))


## Czego brakuje do użycia umiejętności: najpierw postaci (SP, broń), potem warunki walki (extra_check).
func _missing(skill: Skill) -> SkillCheck.Missing:
	var missing := _member.missing_for(skill)
	if missing != SkillCheck.Missing.NONE or not extra_check.is_valid():
		return missing
	return extra_check.call(skill)


func _current_command() -> BattleCommand.Kind:
	return BattleCommand.ORDER[_command_cursor.index]


func _command_open(command: BattleCommand.Kind) -> bool:
	return FlowerChoices.is_command_open(command, _member, _inventory)


## Czy wybierająca postać może teraz użyć ciosu Crux (pełny pasek i postać ma taki cios).
func _can_crux() -> bool:
	return _member != null and _member.stats.crux_skill != null and _member.crux.is_full()


func _hover(skill: Skill) -> void:
	if skill != _hovered:
		_hovered = skill
		skill_hovered.emit(skill)


func _show_info(text: String) -> void:
	_info.show_text(text)


func _row(index: int, align: HorizontalAlignment) -> Label:
	var row := UiStyle.make_label("")
	row.position = PADDING + Vector2(0, index * ROW_HEIGHT)
	row.size.x = LIST_WIDTH - PADDING.x * 2
	row.horizontal_alignment = align
	_list_panel.add_child(row)
	return row


func _shape(texture: Texture2D) -> PackedVector2Array:
	if not _shapes.has(texture):
		_shapes[texture] = FlowerLayout.opaque_offsets(texture.get_image())
	return _shapes[texture]


## Ustawia teksturę środkiem w punkcie `at` (całe piksele).
func _put(rect: TextureRect, at: Vector2) -> void:
	rect.position = (at - rect.size / 2.0).round()


func _texture(parent: Control, texture: Texture2D) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = texture
	rect.size = texture.get_size()
	parent.add_child(rect)
	return rect
