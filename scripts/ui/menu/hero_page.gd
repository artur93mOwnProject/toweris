class_name HeroPage
extends MenuPage
## Zakładka Bohater: karta postaci z portretem, pełnymi statystykami i założoną bronią (tylko podgląd; zmiana
## broni będzie w zakładce Ekwipunek). Strzałki w lewo i w prawo przełączają postać, gdy w drużynie
## jest więcej niż jedna. Od licencji Enter otwiera Kartę Cruxera wybranej postaci (CruxerCard). Treść wierszy daje HeroSheet, wybór postaci PartyPicker.

const MARGIN := 12.0
const TOP := 4.0
const LINE_HEIGHT := UiStyle.LINE_HEIGHT
const NAME_WIDTH := 120.0  ## imię między strzałkami
const ARROW_GAP := 14.0
const PORTRAITS := preload("res://data/portraits.tres")
const PORTRAIT := Rect2(14, 8, 64, 64)
const HEAD_X := 94.0  ## imię, HP i SP stoją obok portretu
const VALUE_X := 140.0  ## wartości lewej kolumny
const RIGHT_COLUMN_X := 236.0  ## prawa kolumna: co statystyki dają w walce
const RIGHT_VALUE_X := 392.0
const VITAL_VALUE_X := 122.0
const BAR_X := 176.0
const BAR_SIZE := Vector2(150, 6)
const COLUMNS := [Rect2(8, 91, 218, 116), Rect2(230, 91, 226, 116)]  ## tło pod statystykami
const BAR_DROP := 7.0  ## pasek tyle pikseli pod górą wiersza: na wysokości środka liter
const COMBAT_LINE := 5
const LICENCE := "licence_earned"

var _picker: PartyPicker
var _bestiary: Bestiary
var _has_flag: Callable
var _card: CruxerCard  ## otwarta Karta; null = zwykły podgląd postaci
var _portrait: TextureRect
var _name: Label
var _level: Label
var _xp: Label
var _weapon: Label
var _vital_labels: Array[Label] = []  ## na zmianę nazwa i wartość
var _base_labels: Array[Label] = []
var _detail_labels: Array[Label] = []
var _bars: Array[HeroSheet.Row] = []


func _init(party: Array[Battler], bestiary: Bestiary, has_flag: Callable) -> void:
	_picker = PartyPicker.new(party)
	_bestiary = bestiary
	_has_flag = has_flag


func _ready() -> void:
	_build()
	_refresh()


func handle(event: InputEvent) -> bool:
	if _card:
		if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel"):
			_show_card(false)
			return true
		return _card.handle(event)
	if _has_card() and event.is_action_pressed("ui_accept"):
		_show_card(true)
		return true
	var delta := 0
	if event.is_action_pressed("move_left") or event.is_action_pressed("ui_left"):
		delta = -1
	elif event.is_action_pressed("move_right") or event.is_action_pressed("ui_right"):
		delta = 1
	if not _picker.step(delta):
		return false
	_refresh()
	return true


func is_busy() -> bool:
	return _card != null


func hint() -> String:
	if _card:
		return ControlNames.fill(tr("MENU_HINT_BACK"))
	if _has_card():
		return ControlNames.fill(tr("HERO_HINT_CARD_PARTY" if _picker.can_switch() else "HERO_HINT_CARD"))
	return ControlNames.fill(tr("HERO_HINT" if _picker.can_switch() else "MENU_HINT"))


func _has_card() -> bool:
	return _has_flag.call(LICENCE)


## Karta zakrywa podgląd postaci; zamknięta wraca do niego.
func _show_card(on: bool) -> void:
	for child: CanvasItem in get_children():
		child.visible = not on
	if on:
		_card = CruxerCard.new(_picker.current(), _bestiary, _has_flag)
		add_child(_card)
	else:
		_card.queue_free()
		_card = null
	queue_redraw()


func _draw() -> void:
	if _card:
		return
	for i in _bars.size():
		var part := _bars[i].part
		var fill := UiStyle.hp_bar_color(part) if i == 0 else UiStyle.COLOR_BAR_SP
		var rect := Rect2(Vector2(BAR_X, _line_y(2 + i) + BAR_DROP), BAR_SIZE)
		UiStyle.draw_bar(self, rect, part, fill, UiStyle.COLOR_BAR_EMPTY)


func _refresh() -> void:
	var hero := _picker.current()
	if hero == null:
		return
	_name.text = hero.display_name()
	_portrait.texture = PORTRAITS.portraits.get(hero.stats.display_name)
	_level.text = tr("HERO_LEVEL") % hero.level
	_xp.text = tr("HERO_XP") % [hero.xp, hero.xp_to_next_level()]
	_bars = HeroSheet.vital_rows(hero)
	_fill(_vital_labels, _bars)
	_fill(_base_labels, HeroSheet.base_rows(hero))
	_fill(_detail_labels, HeroSheet.detail_rows(hero))
	var weapon := hero.equipment.weapon
	_weapon.text = "%s %s" % [tr("EQUIP_WEAPON"), tr(weapon.display_name) if weapon else tr("EQUIP_NONE")]
	queue_redraw()


## Wpisuje wiersze do par etykiet (nazwa, wartość).
func _fill(labels: Array[Label], rows: Array[HeroSheet.Row]) -> void:
	for i in rows.size():
		labels[i * 2].text = tr(rows[i].key)
		labels[i * 2 + 1].text = rows[i].value


func _build() -> void:
	for column: Rect2 in COLUMNS:
		add_child(StripedPanel.new(column, HeroSheet.ROWS_PER_COLUMN, LINE_HEIGHT, _line_y(COMBAT_LINE) - column.position.y))
	var arrow_color := UiStyle.COLOR_INK_HIGHLIGHT if _picker.can_switch() else UiStyle.COLOR_INK_DISABLED
	add_child(UiStyle.make_border(PORTRAIT))
	_portrait = TextureRect.new()
	_portrait.position = PORTRAIT.position
	add_child(_portrait)
	_add_label(Vector2(HEAD_X, _line_y(0)), arrow_color).text = "<"
	_name = _add_label(Vector2(HEAD_X + ARROW_GAP, _line_y(0)))
	_name.size.x = NAME_WIDTH
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_add_label(Vector2(HEAD_X + ARROW_GAP + NAME_WIDTH + 4, _line_y(0)), arrow_color).text = ">"
	_level = _add_label(Vector2(MARGIN, _line_y(0)))
	_level.size.x = size.x - MARGIN * 2
	_level.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_xp = _add_label(Vector2(HEAD_X, _line_y(1)), UiStyle.COLOR_INK_NARRATION)
	for i in 2:
		_add_pair(_vital_labels, Vector2(HEAD_X, _line_y(2 + i)), VITAL_VALUE_X)
	for i in HeroSheet.ROWS_PER_COLUMN:
		_add_pair(_base_labels, Vector2(MARGIN + 2, _line_y(COMBAT_LINE + i)), VALUE_X)
		_add_pair(_detail_labels, Vector2(RIGHT_COLUMN_X, _line_y(COMBAT_LINE + i)), RIGHT_VALUE_X)
	_weapon = _add_label(Vector2(MARGIN, _line_y(3)))
	_weapon.size.x = size.x - MARGIN * 2
	_weapon.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _add_pair(labels: Array[Label], at: Vector2, value_x: float) -> void:
	labels.append(_add_label(at))
	labels.append(_add_label(Vector2(value_x, at.y)))


func _add_label(at: Vector2, color := UiStyle.COLOR_INK) -> Label:
	var label := UiStyle.make_label("", color)
	label.position = at
	add_child(label)
	return label


func _line_y(line: float) -> float:
	return TOP + LINE_HEIGHT * line
