class_name BattlerTag
extends Node2D
## Znacznik potwora w walce na mapie: nad głową nazwa, pasek HP (bez liczb) i ikona zamiaru (EnemyIntent),
## przy rozbitym pancerzu tarcza z licznikiem rund do odrośnięcia. Idzie za postacią (BattleActor).

const BAR_WIDTH := 36
const BAR_HEIGHT := 3
const NAME_RISE := 22  ## nazwa tyle pikseli nad czubkiem postaci, pasek pod nią
const BAR_RISE := 8
const COLOR_FRAME := Color("101830")
const COLOR_EMPTY := Color("4a1c26")
const COLOR_HP := Color("e8504a")
const INTENT_ICONS := {
	EnemyIntent.Kind.ATTACK: preload("res://assets/ui/intent_attack.png"),
}
const GUARD_ICON := preload("res://assets/ui/intent_guard.png")

var actor: BattleActor
var _battler: Battler
var _name: Label
var _intent: Sprite2D
var _guard: Sprite2D
var _guard_turns: Label


func setup(battler: Battler, map_actor: BattleActor) -> void:
	_battler = battler
	actor = map_actor
	_name = UiStyle.make_label(battler.display_name())
	UiStyle.add_outline(_name)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.size.x = 120
	add_child(_name)
	_intent = _icon()
	_guard = _icon()
	_guard.texture = GUARD_ICON
	_guard_turns = UiStyle.make_label("")
	UiStyle.add_outline(_guard_turns)
	add_child(_guard_turns)
	refresh()


func refresh() -> void:
	visible = _battler.is_alive()
	_intent.texture = INTENT_ICONS[EnemyIntent.kind(_battler)]
	var turns := EnemyIntent.guard_returns_in(_battler)
	_guard.visible = turns > 0
	_guard_turns.visible = turns > 0
	_guard_turns.text = str(turns)
	queue_redraw()


func _process(_delta: float) -> void:
	position = (actor.top() - Vector2(0, BAR_RISE)).round()
	_name.position = Vector2(-_name.size.x / 2.0, BAR_RISE - NAME_RISE)
	_intent.position = Vector2(BAR_WIDTH / 2.0 + 8, 1)
	_guard.position = _intent.position + Vector2(11, 0)
	_guard_turns.position = _guard.position + Vector2(4, -10)


func _draw() -> void:
	var left := -BAR_WIDTH / 2
	var part := clampf(float(_battler.hp) / _battler.max_hp(), 0.0, 1.0)
	draw_rect(Rect2(left - 1, -1, BAR_WIDTH + 2, BAR_HEIGHT + 2), COLOR_FRAME)
	draw_rect(Rect2(left, 0, BAR_WIDTH, BAR_HEIGHT), COLOR_EMPTY)
	draw_rect(Rect2(left, 0, roundi(BAR_WIDTH * part), BAR_HEIGHT), COLOR_HP)


func _icon() -> Sprite2D:
	var icon := Sprite2D.new()
	add_child(icon)
	return icon
