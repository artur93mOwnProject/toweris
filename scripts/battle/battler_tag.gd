class_name BattlerTag
extends Node2D
## Znacznik potwora w walce na mapie: nad głową zamiar w dymku (EnemyIntent, IconBubble), przy rozbitym pancerzu niebieski dymek
## z tarczą i licznikiem rund do odrośnięcia. Idzie za postacią (BattleActor). Nazwa i pasek HP (bez liczb) tylko
## przy wyborze celu (show_details), sam pasek chwilę po trafieniu (flash_bar). Wskazany cel ciosu
## (set_targeted): żółta nazwa i kołysząca się strzałka (ArrowBob) nad nią. Przy nazwie odkryta słabość (zielony
## trójkąt w górę) albo odporność (szary w dół) na żywioł wybranego ciosu.

const BAR_WIDTH := 36
const BAR_HEIGHT := 3
const NAME_RISE := 22  ## nazwa tyle pikseli nad czubkiem postaci, pasek pod nią
const BAR_RISE := 8
const COLOR_EMPTY := Color("4a1c26")
const COLOR_HP := Color("e8504a")
const INTENT_ICONS := {
	EnemyIntent.Kind.ATTACK: preload("res://assets/ui/intent_attack.png"),
	EnemyIntent.Kind.CHARGE: preload("res://assets/ui/intent_charge.png"),
	EnemyIntent.Kind.BROKEN: preload("res://assets/ui/intent_broken.png"),
}
const GUARD_ICON := preload("res://assets/ui/intent_guard.png")
const INTENT_FRAMES := {
	EnemyIntent.Kind.ATTACK: IconBubble.Frame.CALM,
	EnemyIntent.Kind.CHARGE: IconBubble.Frame.DANGER,
	EnemyIntent.Kind.BROKEN: IconBubble.Frame.BROKEN,
}
const INTENT_GAP := 10  ## środek dymka tyle pikseli za paskiem HP
const TIP_ABOVE_HEAD := 6  ## czubek ogonka względem znacznika: tuż nad głową
const TIP_BESIDE_BAR := 32  ## obok paska dymek stoi przy tułowiu, żeby nie zasłaniał nazwy swojej ani sąsiada
const GUARD_STEP := 16  ## dymek pancerza tyle pikseli za dymkiem zamiaru
const ARROW_TIP := -18  ## czubek strzałki celu tyle pikseli nad paskiem (nad nazwą, z miejscem na kołysanie)
const ARROW_SIZE := Vector2(7, 4)
const NAMES_FROM := 78.0  ## z nazwą nie wyżej na ekranie: nad nią mieszczą się jeszcze strzałka i komunikat
const FLASH_TIME := 1.0  ## tyle sekund widać pasek HP po trafieniu
const HINT_SIZE := Vector2(9, 5)  ## trójkąt słabości/odporności za nazwą
const HINT_GAP := 3  ## odstęp trójkąta od końca nazwy
const HINT_COLORS := {
	Element.Affinity.WEAK: Color("7be07b"),
	Element.Affinity.RESIST: Color("9aa0b5"),
}

const MARK_ICON := preload("res://assets/ui/intent_thorn.png")  ## Znak ciernia: potrzebny do wspólnej techniki
const MARK_OFFSET := Vector2(-20, -9)  ## lewy górny róg względem czubka dymka zamiaru

var actor: BattleActor
var _shows_intent := true
var _mark: Sprite2D
var _battler: Battler
var _name: Label
var _intent: IconBubble
var _guard: IconBubble
var _guard_turns: Label
var _targeted := false
var _details := false
var _flash_left := 0.0
var _hint := Element.Affinity.NORMAL


func setup(battler: Battler, map_actor: BattleActor, shows_intent := true) -> void:
	_shows_intent = shows_intent
	_battler = battler
	actor = map_actor
	_name = UiStyle.make_label(battler.display_name(), UiStyle.COLOR_TEXT)
	UiStyle.add_outline(_name)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.size.x = 120
	_name.visible = false
	add_child(_name)
	_intent = _bubble()
	_guard = _bubble()
	_guard.show_icon(IconBubble.Frame.GUARD, GUARD_ICON)
	_mark = Sprite2D.new()
	_mark.texture = MARK_ICON
	_mark.centered = false
	add_child(_mark)
	_guard_turns = UiStyle.make_label("", UiStyle.COLOR_TEXT)
	UiStyle.add_outline(_guard_turns)
	add_child(_guard_turns)
	refresh()


func refresh() -> void:
	visible = _battler.is_alive()
	_intent.visible = _shows_intent
	_mark.visible = _battler.status.has(StatusSet.Kind.MARKED)
	var intent := EnemyIntent.kind(_battler)
	var own_icon := _battler.charge.move.icon if intent == EnemyIntent.Kind.CHARGE else null
	_intent.show_icon(INTENT_FRAMES[intent], own_icon if own_icon else INTENT_ICONS[intent])
	var turns := EnemyIntent.guard_returns_in(_battler)
	_guard.visible = turns > 0
	_guard_turns.visible = turns > 0
	_guard_turns.text = str(turns)
	queue_redraw()


## Pokazuje (albo chowa) nazwę i pasek HP, np. na czas wyboru celu; `hint` to odkryta słabość albo odporność.
func show_details(on: bool, hint := Element.Affinity.NORMAL) -> void:
	_details = on
	_hint = hint if on else Element.Affinity.NORMAL
	_name.visible = on
	queue_redraw()


## Pokazuje sam pasek HP na FLASH_TIME sekund (np. po trafieniu, żeby widać było ubytek).
func flash_bar() -> void:
	_flash_left = FLASH_TIME
	queue_redraw()


## Zaznacza (albo odznacza) znacznik jako wskazany cel ciosu.
func set_targeted(on: bool) -> void:
	_targeted = on
	_name.add_theme_color_override("font_color", UiStyle.COLOR_HIGHLIGHT if on else UiStyle.COLOR_TEXT)
	queue_redraw()


## Miejsce czubka dymka zamiaru względem znacznika: nad głową potwora, a gdy widać nazwę i pasek HP, za paskiem.
static func intent_offset(beside_bar: bool) -> Vector2:
	return Vector2(BAR_WIDTH / 2.0 + INTENT_GAP, TIP_BESIDE_BAR) if beside_bar else Vector2(0, TIP_ABOVE_HEAD)


## O ile niżej postawić znacznik z nazwą, żeby u wysokiego potwora nie chował się pod komunikatem u góry ekranu.
static func name_drop(screen_y: float) -> float:
	return maxf(NAMES_FROM - screen_y, 0.0)


func _process(delta: float) -> void:
	position = (actor.top() - Vector2(0, BAR_RISE)).round()
	if _details:
		position.y += name_drop(get_global_transform_with_canvas().origin.y)
	_name.position = Vector2(-_name.size.x / 2.0, BAR_RISE - NAME_RISE)
	_intent.position = intent_offset(_details or _flash_left > 0.0)
	_guard.position = _intent.position + Vector2(GUARD_STEP, 0)
	_mark.position = _intent.position + MARK_OFFSET
	_guard_turns.position = _guard.position + Vector2(9, -18)
	if _flash_left > 0.0:
		_flash_left -= delta
		if _flash_left <= 0.0:
			queue_redraw()
	if _targeted:
		queue_redraw()  # strzałka się kołysze


func _draw() -> void:
	if _details or _flash_left > 0.0:
		var part := float(_battler.hp) / _battler.max_hp()
		UiStyle.draw_bar(self, Rect2(-BAR_WIDTH / 2, 0, BAR_WIDTH, BAR_HEIGHT), part, COLOR_HP, COLOR_EMPTY)
	if HINT_COLORS.has(_hint):
		_draw_hint()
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


## Trójkąt za nazwą: czubkiem w górę przy słabości, w dół przy odporności, z ciemnym obrysem.
func _draw_hint() -> void:
	var up := _hint == Element.Affinity.WEAK
	var font := _name.get_theme_font("font")
	var text_width := font.get_string_size(_name.text, HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.FONT_SIZE).x
	var center := (_name.position + Vector2((_name.size.x + text_width) / 2.0 + HINT_GAP + HINT_SIZE.x / 2.0,
			_name.size.y / 2.0 - 1)).round()
	var tip := center + Vector2(0, -HINT_SIZE.y / 2.0 if up else HINT_SIZE.y / 2.0)
	var back := center + Vector2(0, HINT_SIZE.y / 2.0 if up else -HINT_SIZE.y / 2.0)
	var half := HINT_SIZE.x / 2.0
	var lean := -1.0 if up else 1.0  # obrys o piksel dalej od środka
	draw_colored_polygon(PackedVector2Array([tip + Vector2(0, lean), back + Vector2(-half - 1, -lean),
			back + Vector2(half + 1, -lean)]), UiStyle.COLOR_OUTLINE)
	draw_colored_polygon(PackedVector2Array([tip, back + Vector2(-half, 0), back + Vector2(half, 0)]), HINT_COLORS[_hint])


func _bubble() -> IconBubble:
	var bubble := IconBubble.new()
	add_child(bubble)
	return bubble
