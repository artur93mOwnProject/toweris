class_name BattlerTag
extends Node2D
## Znacznik postaci w walce na mapie: pod stopami paski HP (i SP bohatera), nad głową ikona zamiaru
## potwora (EnemyIntent) z licznikiem rund do odrośnięcia pancerza. Idzie za postacią (BattleActor).

const BAR_WIDTH := 20
const BAR_GAP := 9  ## paski tyle pikseli pod stopami (pod cieniem)
const COLOR_FRAME := Color("101830")
const COLOR_EMPTY := Color("4a1c26")
const COLOR_HP := Color("6cd05a")
const COLOR_HP_LOW := Color("e8504a")
const COLOR_SP := Color("5aa8f0")
const INTENT_ICONS := {
	EnemyIntent.Kind.ATTACK: preload("res://assets/ui/intent_attack.png"),
}
const GUARD_ICON := preload("res://assets/ui/intent_guard.png")
const LOW_HP := 0.3  ## poniżej tej części HP pasek robi się czerwony

var actor: BattleActor
var _battler: Battler
var _show_sp := false
var _intent: Sprite2D
var _guard: Sprite2D
var _guard_turns: Label


func setup(battler: Battler, map_actor: BattleActor, show_sp: bool, show_intent: bool) -> void:
	_battler = battler
	actor = map_actor
	_show_sp = show_sp
	if show_intent:
		_intent = _icon()
		_guard = _icon()
		_guard.texture = GUARD_ICON
		_guard_turns = UiStyle.make_label("")
		UiStyle.add_outline(_guard_turns)
		add_child(_guard_turns)
	refresh()


func refresh() -> void:
	visible = _battler.is_alive()
	if _intent:
		_intent.texture = INTENT_ICONS[EnemyIntent.kind(_battler)]
		var turns := EnemyIntent.guard_returns_in(_battler)
		_guard.visible = turns > 0
		_guard_turns.visible = turns > 0
		_guard_turns.text = str(turns)
	queue_redraw()


func _process(_delta: float) -> void:
	position = actor.feet().round()
	if _intent:
		var top := (actor.top() - position).round()
		_intent.position = top + Vector2(0, -6)
		_guard.position = _intent.position + Vector2(11, 0)
		_guard_turns.position = _guard.position + Vector2(4, -10)


func _draw() -> void:
	var y := BAR_GAP
	_bar(y, float(_battler.hp) / _battler.max_hp(), COLOR_HP_LOW if _battler.hp < _battler.max_hp() * LOW_HP else COLOR_HP)
	if _show_sp and _battler.max_sp() > 0:
		_bar(y + 3, float(_battler.sp) / _battler.max_sp(), COLOR_SP)


## Pasek 1 px wysokości w ramce: pełny = `part` 1.0; zawsze całe piksele.
func _bar(y: int, part: float, color: Color) -> void:
	var left := -BAR_WIDTH / 2
	draw_rect(Rect2(left - 1, y - 1, BAR_WIDTH + 2, 3), COLOR_FRAME)
	draw_rect(Rect2(left, y, BAR_WIDTH, 1), COLOR_EMPTY)
	draw_rect(Rect2(left, y, roundi(BAR_WIDTH * clampf(part, 0.0, 1.0)), 1), color)


func _icon() -> Sprite2D:
	var icon := Sprite2D.new()
	add_child(icon)
	return icon
