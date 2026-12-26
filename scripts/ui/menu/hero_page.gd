class_name HeroPage
extends MenuPage
## Zakładka Bohater: karta postaci z pełnymi statystykami i założoną bronią (tylko podgląd; zmiana
## broni będzie w zakładce Ekwipunek). Strzałki w lewo i w prawo przełączają postać, gdy w drużynie
## jest więcej niż jedna. Treść wierszy daje HeroSheet, wybór postaci PartyPicker.

const MARGIN := 12.0
const TOP := 4.0
const LINE_HEIGHT := UiStyle.LINE_HEIGHT
const NAME_WIDTH := 140.0  ## imię między strzałkami
const ARROW_GAP := 14.0
const VALUE_X := 130.0  ## wartości lewej kolumny
const RIGHT_COLUMN_X := 236.0  ## prawa kolumna: co statystyki dają w walce
const RIGHT_VALUE_X := 386.0
const BAR_X := 196.0
const BAR_SIZE := Vector2(120, 6)
const BAR_DROP := 7.0  ## pasek tyle pikseli pod górą wiersza: na wysokości środka liter
const SEPARATOR_LINE := 4.5
const COMBAT_LINE := 5

var _picker: PartyPicker
var _name: Label
var _level: Label
var _xp: Label
var _weapon: Label
var _vital_labels: Array[Label] = []  ## na zmianę nazwa i wartość
var _base_labels: Array[Label] = []
var _detail_labels: Array[Label] = []
var _bars: Array[HeroSheet.Row] = []


func _init(party: Array[Battler]) -> void:
	_picker = PartyPicker.new(party)


func _ready() -> void:
	_build()
	_refresh()


func handle(event: InputEvent) -> bool:
	var delta := 0
	if event.is_action_pressed("move_left") or event.is_action_pressed("ui_left"):
		delta = -1
	elif event.is_action_pressed("move_right") or event.is_action_pressed("ui_right"):
		delta = 1
	if not _picker.step(delta):
		return false
	_refresh()
	return true


func hint() -> String:
	return ControlNames.fill(tr("HERO_HINT")) if _picker.can_switch() else ControlNames.fill(tr("MENU_HINT"))


func _draw() -> void:
	draw_rect(Rect2(MARGIN, _line_y(SEPARATOR_LINE), size.x - MARGIN * 2, 1), UiStyle.COLOR_INK_DISABLED)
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
	var arrow_color := UiStyle.COLOR_INK_HIGHLIGHT if _picker.can_switch() else UiStyle.COLOR_INK_DISABLED
	_add_label(Vector2(MARGIN, _line_y(0)), arrow_color).text = "<"
	_name = _add_label(Vector2(MARGIN + ARROW_GAP, _line_y(0)))
	_name.size.x = NAME_WIDTH
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_add_label(Vector2(MARGIN + ARROW_GAP + NAME_WIDTH + 4, _line_y(0)), arrow_color).text = ">"
	_level = _add_label(Vector2(MARGIN, _line_y(0)))
	_level.size.x = size.x - MARGIN * 2
	_level.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_xp = _add_label(Vector2(MARGIN, _line_y(1)), UiStyle.COLOR_INK_NARRATION)
	for i in 2:
		_add_pair(_vital_labels, Vector2(MARGIN, _line_y(2 + i)), VALUE_X)
	for i in HeroSheet.ROWS_PER_COLUMN:
		_add_pair(_base_labels, Vector2(MARGIN, _line_y(COMBAT_LINE + i)), VALUE_X)
		_add_pair(_detail_labels, Vector2(RIGHT_COLUMN_X, _line_y(COMBAT_LINE + i)), RIGHT_VALUE_X)
	_weapon = _add_label(Vector2(MARGIN, _line_y(1)))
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
