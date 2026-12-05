class_name PartyCard
extends Panel
## Karta bohatera w walce (prawy dolny róg): imię, HP i SP liczbami i grubymi paskami, tarcza przy
## obronie. Postać, która teraz wybiera, ma złote imię.

const SIZE := Vector2(156, 42)
const BAR_X := 22
const BAR_WIDTH := 70
const BAR_HEIGHT := 4
const HP_Y := 21
const SP_Y := 33
const VALUE_X := 98
const LOW_HP := 0.3  ## poniżej tej części HP pasek robi się czerwony
const COLOR_FRAME := Color("101830")
const COLOR_EMPTY := Color("3a2030")
const COLOR_HP := Color("6cd05a")
const COLOR_HP_LOW := Color("e8504a")
const COLOR_SP := Color("5aa8f0")
const DEFEND_ICON := preload("res://assets/ui/flower/icon_shield.png")

var _battler: Battler
var _name: Label
var _hp: Label
var _sp: Label
var _defend: TextureRect


static func create(battler: Battler) -> PartyCard:
	var card := PartyCard.new()
	card._battler = battler
	return card


func _ready() -> void:
	var style := UiStyle.make_panel(Rect2()).get_theme_stylebox("panel")
	add_theme_stylebox_override("panel", style)
	size = SIZE
	_name = _label(Vector2(8, 3))
	_hp = _label(Vector2(VALUE_X, HP_Y - 7))
	_sp = _label(Vector2(VALUE_X, SP_Y - 7))
	_label(Vector2(8, HP_Y - 7)).text = "HP"
	_label(Vector2(8, SP_Y - 7)).text = "SP"
	_defend = TextureRect.new()
	_defend.texture = DEFEND_ICON
	_defend.position = Vector2(SIZE.x - 18, 4)
	add_child(_defend)
	refresh(false)


func refresh(current: bool) -> void:
	_name.text = _battler.display_name()
	_name.add_theme_color_override("font_color", UiStyle.COLOR_HIGHLIGHT if current else UiStyle.COLOR_TEXT)
	_hp.text = "%d/%d" % [_battler.hp, _battler.max_hp()]
	_sp.text = "%d/%d" % [_battler.sp, _battler.max_sp()]
	_defend.visible = _battler.defending and _battler.is_alive()
	modulate = Color.WHITE if _battler.is_alive() else UiStyle.COLOR_DISABLED
	queue_redraw()


func _draw() -> void:
	var hp_part := float(_battler.hp) / _battler.max_hp()
	_bar(HP_Y, hp_part, COLOR_HP_LOW if hp_part < LOW_HP else COLOR_HP)
	if _battler.max_sp() > 0:
		_bar(SP_Y, float(_battler.sp) / _battler.max_sp(), COLOR_SP)


func _bar(y: int, part: float, color: Color) -> void:
	draw_rect(Rect2(BAR_X - 1, y - 1, BAR_WIDTH + 2, BAR_HEIGHT + 2), COLOR_FRAME)
	draw_rect(Rect2(BAR_X, y, BAR_WIDTH, BAR_HEIGHT), COLOR_EMPTY)
	draw_rect(Rect2(BAR_X, y, roundi(BAR_WIDTH * clampf(part, 0.0, 1.0)), BAR_HEIGHT), color)


func _label(at: Vector2) -> Label:
	var label := UiStyle.make_label("")
	label.position = at
	add_child(label)
	return label
