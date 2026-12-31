class_name CardScreen
extends CanvasLayer
## Wręczenie Karty Cruxera: karta wsuwa się od dołu na przyciemniony świat, można ją obejrzeć i zamknąć Enterem albo Esc.
## Użycie: await CardScreen.present(self, bohater, bestiariusz, Game.has_flag).

signal _closed

const LAYER := 65
const PANEL := Rect2(8, 18, 464, 236)
const HINT_Y := 212.0
const MARGIN := 14.0
const FRAME_EDGE := 8.0
const SLIDE_TIME := 0.6
const DIM_ALPHA := 0.6

var _dim := ColorRect.new()
var _window: Panel
var _card: CruxerCard
var _ready_to_close := false


static func present(parent: Node, member: Battler, bestiary: Bestiary, has_flag: Callable) -> void:
	var screen := CardScreen.new()
	screen.name = "CardScreen"
	screen._card = CruxerCard.new(member, bestiary, has_flag)
	parent.add_child(screen)
	await screen._closed
	await screen._slide(PANEL.position.y, get_height(), 0.0)
	screen.queue_free()


static func get_height() -> float:
	return PANEL.end.y + 40.0


func _ready() -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_dim.color = Color(UiStyle.COLOR_OUTLINE, DIM_ALPHA)
	_dim.size = get_viewport().get_visible_rect().size
	_dim.modulate.a = 0.0
	add_child(_dim)
	_window = UiStyle.make_panel(PANEL)
	var frame := UiStyle.window_style(true)
	frame.set_expand_margin_all(FRAME_EDGE)
	_window.add_theme_stylebox_override("panel", frame)
	add_child(_window)
	_window.add_child(_card)
	var hint := UiStyle.make_label(ControlNames.fill(tr("CARD_HINT_CLOSE")), UiStyle.COLOR_INK_NARRATION)
	hint.position = Vector2(MARGIN, HINT_Y)
	hint.size.x = PANEL.size.x - MARGIN * 2
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_window.add_child(hint)
	Sound.play(&"quest")
	await _slide(get_height(), PANEL.position.y, 1.0)
	_ready_to_close = true


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		return
	get_viewport().set_input_as_handled()
	if not _ready_to_close:
		return
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel"):
		_ready_to_close = false
		Sound.play(&"confirm")
		_closed.emit()
	elif _card.handle(event):
		Sound.menu(event)


func _slide(from: float, to: float, dim: float) -> void:
	var tween := create_tween().set_parallel()
	tween.tween_method(func(y: float) -> void: _window.position.y = roundf(y), from, to, SLIDE_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(_dim, "modulate:a", dim, SLIDE_TIME)
	await tween.finished
