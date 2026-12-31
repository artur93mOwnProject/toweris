class_name PartyCard
extends Panel
## Karta bohatera w walce (prawy dolny róg): imię, HP i SP liczbami i grubymi paskami, tarcza przy
## obronie, przy truciźnie jej ikona i liczba tur do końca, znak ostrzegawczy, gdy celuje w nią mocny cios, i ikona korzeni albo pyłu, gdy jest oplątana albo oślepiona. Postać, która teraz wybiera, ma złote imię.

const SIZE := Vector2(156, 50)
const COMPACT_SIZE := Vector2(168, 29)  ## przy kilku osobach: imię po lewej, paski obok, żeby karty nie zasłaniały walczących
const BAR_HEIGHT := 4
const LABEL_RISE := 8  ## napis tyle pikseli nad paskiem: środek wielkich liter na wysokości paska
const COLOR_POISON := Color("9b5fc0")  ## pasek HP otrutego
const DEFEND_ICON := preload("res://assets/ui/flower/icon_shield.png")
const POISON_ICON := preload("res://assets/ui/intent_spores.png")
const HELD_ICON := preload("res://assets/ui/intent_roots.png")  ## oplątany korzeniami
const BLIND_ICON := preload("res://assets/ui/intent_dust.png")
const THREAT_ICON := preload("res://assets/ui/intent_charge.png")  ## ta sama ikona, co nad szykującym się wrogiem

var threatened := false  ## w tę postać celuje szykowany mocny cios (odśwież przez refresh)

var _battler: Battler
var _compact := false
var _name: Label
var _hp: Label
var _sp: Label
var _defend: TextureRect
var _threat: TextureRect
var _trouble: TextureRect  # korzenie albo oślepienie
var _poison: TextureRect
var _poison_turns: Label


## `compact`: niska karta dla drużyny z kilku osób.
static func create(battler: Battler, compact := false) -> PartyCard:
	var card := PartyCard.new()
	card._battler = battler
	card._compact = compact
	return card


static func size_for(compact: bool) -> Vector2:
	return COMPACT_SIZE if compact else SIZE


func _ready() -> void:
	add_theme_stylebox_override("panel", UiStyle.window_style())
	size = size_for(_compact)
	var bar := _bar_rect(0)
	var value_x := 128.0 if _compact else 98.0
	var label_x := 62.0 if _compact else 8.0
	_name = _label(Vector2(8, 1))
	_hp = _label(Vector2(value_x, bar.position.y - LABEL_RISE))
	_sp = _label(Vector2(value_x, _bar_rect(1).position.y - LABEL_RISE))
	_label(Vector2(label_x, bar.position.y - LABEL_RISE)).text = "HP"
	_label(Vector2(label_x, _bar_rect(1).position.y - LABEL_RISE)).text = "SP"
	_defend = _icon(DEFEND_ICON, Vector2(8, 15) if _compact else Vector2(SIZE.x - 18, 4))
	_threat = _icon(THREAT_ICON, Vector2(20, 14) if _compact else Vector2(SIZE.x - 32, 4))
	var poison_at := Vector2(32, 14) if _compact else Vector2(108, 5)
	_poison = _icon(POISON_ICON, poison_at)
	_poison_turns = _label(poison_at + (Vector2(9, -4) if _compact else Vector2(13, -4)))
	_trouble = _icon(HELD_ICON, Vector2(49, 14) if _compact else Vector2(SIZE.x - 46, 4))
	refresh(false)


## Ile tur jeszcze zadziała trucizna (pusty = nie jest otruty).
static func poison_text(battler: Battler) -> String:
	var turns := battler.status.turns_left(StatusSet.Kind.POISONED)
	return str(turns) if turns > 0 else ""


func refresh(current: bool) -> void:
	_name.text = _battler.display_name()
	UiStyle.paint_choice(_name, current)
	_hp.text = "%d/%d" % [_battler.hp, _battler.max_hp()]
	_sp.text = "%d/%d" % [_battler.sp, _battler.max_sp()]
	_defend.visible = _battler.defending and _battler.is_alive()
	_threat.visible = threatened
	_poison_turns.text = poison_text(_battler)
	_poison.visible = not _poison_turns.text.is_empty()
	var held := _battler.status.has(StatusSet.Kind.HELD)
	_trouble.texture = HELD_ICON if held else BLIND_ICON
	_trouble.visible = _battler.is_alive() and (held or _battler.status.has(StatusSet.Kind.BLINDED))
	modulate = Color.WHITE if _battler.is_alive() else UiStyle.COLOR_DISABLED
	queue_redraw()


func _draw() -> void:
	var hp_part := float(_battler.hp) / _battler.max_hp()
	var poisoned := _battler.status.has(StatusSet.Kind.POISONED)
	_bar(0, hp_part, COLOR_POISON if poisoned else UiStyle.hp_bar_color(hp_part))
	if _battler.max_sp() > 0:
		_bar(1, float(_battler.sp) / _battler.max_sp(), UiStyle.COLOR_BAR_SP)


## Pasek nr `row` (0 = HP, 1 = SP): z odstępem od napisu „HP”/„SP”.
func _bar_rect(row: int) -> Rect2:
	return Rect2(80, 9 + row * 11, 44, BAR_HEIGHT) if _compact else Rect2(26, 24 + row * 14, 66, BAR_HEIGHT)


func _bar(row: int, part: float, color: Color) -> void:
	UiStyle.draw_bar(self, _bar_rect(row), part, color, UiStyle.COLOR_BAR_EMPTY)


func _icon(texture: Texture2D, at: Vector2) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = texture
	icon.position = at
	add_child(icon)
	return icon


func _label(at: Vector2) -> Label:
	var label := UiStyle.make_label("")
	label.position = at
	add_child(label)
	return label
