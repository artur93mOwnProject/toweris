class_name PartyCard
extends Panel
## Karta bohatera w walce (prawy dolny róg): imię, HP i SP liczbami i grubymi paskami, tarcza przy
## obronie. Postać, która teraz wybiera, ma złote imię.

const SIZE := Vector2(156, 50)
const BAR_X := 26  ## pasek z odstępem od napisu „HP”/„SP”
const BAR_WIDTH := 66
const BAR_HEIGHT := 4
const HP_Y := 24
const SP_Y := 38
const LABEL_RISE := 8  ## napis tyle pikseli nad paskiem: środek wielkich liter na wysokości paska
const VALUE_X := 98
const COLOR_POISON := Color("9b5fc0")  ## pasek HP otrutego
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
	add_theme_stylebox_override("panel", UiStyle.window_style())
	size = SIZE
	_name = _label(Vector2(8, 1))
	_hp = _label(Vector2(VALUE_X, HP_Y - LABEL_RISE))
	_sp = _label(Vector2(VALUE_X, SP_Y - LABEL_RISE))
	_label(Vector2(8, HP_Y - LABEL_RISE)).text = "HP"
	_label(Vector2(8, SP_Y - LABEL_RISE)).text = "SP"
	_defend = TextureRect.new()
	_defend.texture = DEFEND_ICON
	_defend.position = Vector2(SIZE.x - 18, 4)
	add_child(_defend)
	refresh(false)


func refresh(current: bool) -> void:
	_name.text = _battler.display_name()
	UiStyle.paint_choice(_name, current)
	_hp.text = "%d/%d" % [_battler.hp, _battler.max_hp()]
	_sp.text = "%d/%d" % [_battler.sp, _battler.max_sp()]
	_defend.visible = _battler.defending and _battler.is_alive()
	modulate = Color.WHITE if _battler.is_alive() else UiStyle.COLOR_DISABLED
	queue_redraw()


func _draw() -> void:
	var hp_part := float(_battler.hp) / _battler.max_hp()
	var poisoned := _battler.status.has(StatusSet.Kind.POISONED)
	_bar(HP_Y, hp_part, COLOR_POISON if poisoned else UiStyle.hp_bar_color(hp_part))
	if _battler.max_sp() > 0:
		_bar(SP_Y, float(_battler.sp) / _battler.max_sp(), UiStyle.COLOR_BAR_SP)


func _bar(y: int, part: float, color: Color) -> void:
	UiStyle.draw_bar(self, Rect2(BAR_X, y, BAR_WIDTH, BAR_HEIGHT), part, color, UiStyle.COLOR_BAR_EMPTY)


func _label(at: Vector2) -> Label:
	var label := UiStyle.make_label("")
	label.position = at
	add_child(label)
	return label
