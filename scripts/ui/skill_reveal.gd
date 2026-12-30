class_name SkillReveal
extends CanvasLayer
## Scena „Nowa umiejętność!”: kwiat w kolorze jej płatka otwiera się na środku ekranu, wyskakuje z niego duża ikona,
## sypią się płatki, a pod spodem jest nazwa i opis. Czeka na Enter; świat stoi, dopóki trwa.
## Użycie: await SkillReveal.present(self, skill). Ta sama scena u nauczyciela i w walce.

signal _closed

const LAYER := 70
const SCREEN := Vector2(480, 270)
const CENTER := Vector2(240, 104)
const DIM := Color("0a1024", 0.9)
const OPEN_TIME := 0.45  ## kwiat się otwiera
const POP_AT := 0.32  ## wyskakuje ikona
const POP_TIME := 0.22
const TEXT_AT := 0.62
const READY_AT := 0.9  ## od kiedy Enter zamyka scenę
const PETALS := 5
const PETAL_LENGTH := 78.0
const PETAL_WIDTH := 30.0
const RAYS := 12
const RAY_LENGTH := 300.0
const RAY_SPEED := 0.12
const ICON_SCALE := 4
const CONFETTI := 34
const GRAVITY := 70.0
const HINT_BLINK := 0.6
const TITLE_Y := 4.0
const NAME_Y := 176.0
const PETAL_Y := 210.0
const TEXT_Y := 226.0

var _skill: Skill
var _canvas := Control.new()
var _texts := Control.new()
var _hint: Label
var _time := 0.0
var _popped := false
var _confetti: Array[Dictionary] = []  # speed, size, light


static func present(parent: Node, skill: Skill) -> void:
	var reveal := SkillReveal.new()
	reveal.name = "SkillReveal"
	reveal._skill = skill
	parent.add_child(reveal)
	await reveal._closed
	reveal.queue_free()


## Jak duża jest ikona w chwili `time`: rośnie o całe piksele, na moment ponad miarę, potem osiada.
static func icon_scale(time: float) -> int:
	if time < POP_AT:
		return 0
	var part := (time - POP_AT) / POP_TIME
	return ceili(part * (ICON_SCALE + 1)) if part < 1.0 else ICON_SCALE


func _ready() -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_canvas.size = SCREEN
	_canvas.draw.connect(_paint)
	add_child(_canvas)
	_texts.modulate.a = 0.0
	add_child(_texts)
	var color: Color = Petal.COLORS[_skill.petal]
	_text(tr("SKILL_REVEAL_TITLE"), TITLE_Y, UiStyle.COLOR_HIGHLIGHT, UiStyle.TITLE_FONT_SIZE)
	_text(tr(_skill.display_name), NAME_Y, UiStyle.COLOR_TEXT, UiStyle.TITLE_FONT_SIZE)
	_text("%s, %s" % [tr(Petal.NAMES[_skill.petal]), tr("SKILL_COST") % _skill.sp_cost], PETAL_Y, color.lightened(0.35))
	_text(tr(_skill.description), TEXT_Y, UiStyle.COLOR_NARRATION).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint = _text(">", SCREEN.y - 20.0, UiStyle.COLOR_HIGHLIGHT)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for i in CONFETTI:
		var speed := Vector2.UP.rotated(randf_range(-PI, PI)) * randf_range(50.0, 170.0) + Vector2(0, -40)
		_confetti.append({speed = speed, size = randi_range(2, 4), light = randf_range(-0.1, 0.5)})


func _process(delta: float) -> void:
	_time += delta
	if not _popped and _time >= POP_AT:
		_popped = true
		Sound.play(&"power_up")
	_texts.modulate.a = clampf((_time - TEXT_AT) / 0.25, 0.0, 1.0)
	_hint.visible = _time > READY_AT and fmod(_time, HINT_BLINK * 2.0) < HINT_BLINK
	_canvas.queue_redraw()


## Bierze klawisze przed oknami pod spodem, żeby Enter niczego w nich nie wybrał.
func _input(event: InputEvent) -> void:
	if not (event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton or event is InputEventAction):
		return
	get_viewport().set_input_as_handled()
	if _time > READY_AT and (event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel")):
		set_process_input(false)
		Sound.play(&"confirm")
		_closed.emit()


func _paint() -> void:
	var color: Color = Petal.COLORS[_skill.petal]
	var open := 1.0 - pow(1.0 - clampf(_time / OPEN_TIME, 0.0, 1.0), 3.0)
	_canvas.draw_rect(Rect2(Vector2.ZERO, SCREEN), Color(DIM, DIM.a * open))
	if open < 0.05:  # promienie i płatki o zerowej długości nie są wielokątami
		return
	for i in RAYS:
		var dir := Vector2.UP.rotated(TAU * i / RAYS + _time * RAY_SPEED)
		var side := dir.orthogonal() * RAY_LENGTH * 0.11
		var tip := CENTER + dir * RAY_LENGTH * open
		_canvas.draw_colored_polygon(PackedVector2Array([CENTER, tip + side, tip - side]), Color(color.lightened(0.3), 0.13 + 0.05 * (i % 2)))
	for i in PETALS:  # tylne, ciemniejsze płatki w przerwach między przednimi
		PetalShape.paint(_canvas, CENTER, Vector2.UP.rotated(TAU * (i + 0.5) / PETALS), 8.0, PETAL_LENGTH * 0.86 * open, PETAL_WIDTH * open, color.darkened(0.35))
	for i in PETALS:
		PetalShape.paint(_canvas, CENTER, Vector2.UP.rotated(TAU * i / PETALS), 8.0, PETAL_LENGTH * open, PETAL_WIDTH * open, color)
	_paint_confetti(color)
	var zoom := icon_scale(_time)
	if zoom > 0 and _skill.icon:
		var side := _skill.icon.get_size() * zoom
		var rect := Rect2((CENTER - side / 2.0).round(), side)
		_canvas.draw_rect(rect.grow(4), Color(UiStyle.COLOR_OUTLINE, 0.45))
		_canvas.draw_texture_rect(_skill.icon, rect, false)
		if _time < POP_AT + POP_TIME:
			_canvas.draw_rect(rect, Color(1, 1, 1, 0.75))


func _paint_confetti(color: Color) -> void:
	var t := _time - POP_AT
	if t < 0.0:
		return
	for piece in _confetti:
		var at: Vector2 = CENTER + piece.speed * t + Vector2(0, GRAVITY * t * t)
		if at.y < SCREEN.y:
			var wide: int = piece.size if fmod(t * 4.0 + piece.light * 9.0, 2.0) < 1.0 else 1  # płatek obraca się w locie
			_canvas.draw_rect(Rect2(at.round(), Vector2(wide, piece.size)), color.lightened(maxf(piece.light, 0.0)))


func _text(text: String, y: float, color: Color, font_size := UiStyle.FONT_SIZE) -> Label:
	var label := UiStyle.make_label(text, color)
	UiStyle.add_outline(label)
	label.add_theme_font_size_override("font_size", font_size)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = Vector2(30, y)
	label.size.x = SCREEN.x - 60
	_texts.add_child(label)
	return label
