class_name BattlerTag
extends Node2D
## Znacznik potwora w walce na mapie: nad głową nazwa, pasek HP (bez liczb) i ikona zamiaru (EnemyIntent),
## przy rozbitym pancerzu tarcza z licznikiem rund do odrośnięcia. Idzie za postacią (BattleActor).
## Wskazany jako cel ciosu (set_targeted): żółta nazwa i kołysząca się strzałka (ArrowBob) nad nią.

const BAR_WIDTH := 36
const BAR_HEIGHT := 3
const NAME_RISE := 22  ## nazwa tyle pikseli nad czubkiem postaci, pasek pod nią
const BAR_RISE := 8
const COLOR_EMPTY := Color("4a1c26")
const COLOR_HP := Color("e8504a")
const INTENT_ICONS := {
	EnemyIntent.Kind.ATTACK: preload("res://assets/ui/intent_attack.png"),
}
const GUARD_ICON := preload("res://assets/ui/intent_guard.png")
const ARROW_TIP := -18  ## czubek strzałki celu tyle pikseli nad paskiem (nad nazwą, z miejscem na kołysanie)
const ARROW_SIZE := Vector2(7, 4)

var actor: BattleActor
var _battler: Battler
var _name: Label
var _intent: Sprite2D
var _guard: Sprite2D
var _guard_turns: Label
var _targeted := false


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


## Zaznacza (albo odznacza) znacznik jako wskazany cel ciosu.
func set_targeted(on: bool) -> void:
	_targeted = on
	_name.add_theme_color_override("font_color", UiStyle.COLOR_HIGHLIGHT if on else UiStyle.COLOR_TEXT)
	queue_redraw()


func _process(_delta: float) -> void:
	position = (actor.top() - Vector2(0, BAR_RISE)).round()
	_name.position = Vector2(-_name.size.x / 2.0, BAR_RISE - NAME_RISE)
	_intent.position = Vector2(BAR_WIDTH / 2.0 + 8, 1)
	_guard.position = _intent.position + Vector2(11, 0)
	_guard_turns.position = _guard.position + Vector2(4, -10)
	if _targeted:
		queue_redraw()  # strzałka się kołysze


func _draw() -> void:
	var part := float(_battler.hp) / _battler.max_hp()
	UiStyle.draw_bar(self, Rect2(-BAR_WIDTH / 2, 0, BAR_WIDTH, BAR_HEIGHT), part, COLOR_HP, COLOR_EMPTY)
	if _targeted:
		_draw_arrow(Vector2(0, ARROW_TIP) + Vector2(ArrowBob.offset(Time.get_ticks_msec() / 1000.0, Vector2i.DOWN)))


## Strzałka ostrzem w dół z czubkiem w `tip`: biała z ciemnym obrysem (jak liczby i nazwy).
func _draw_arrow(tip: Vector2) -> void:
	var half := ARROW_SIZE.x / 2.0
	var outline := PackedVector2Array([tip + Vector2(0, 1), tip + Vector2(-half - 1, -ARROW_SIZE.y - 1),
			tip + Vector2(half + 1, -ARROW_SIZE.y - 1)])
	draw_colored_polygon(outline, UiStyle.COLOR_OUTLINE)
	var fill := PackedVector2Array([tip, tip + Vector2(-half, -ARROW_SIZE.y), tip + Vector2(half, -ARROW_SIZE.y)])
	draw_colored_polygon(fill, UiStyle.COLOR_TEXT)


func _icon() -> Sprite2D:
	var icon := Sprite2D.new()
	add_child(icon)
	return icon
