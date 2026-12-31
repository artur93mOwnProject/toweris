class_name PinMoment
extends CanvasLayer
## Zbliżenie na szal ojca: puste miejsce, nad nie spływa Liść Hanataki, jego cień się schodzi, szpilka wchodzi w stare
## dziurki i miejsce jest pełne. Czeka na Enter; świat stoi, dopóki trwa. Użycie: await PinMoment.present(self).

signal _closed

const LAYER := 70
const SCREEN := Vector2(480, 270)
const SCARF := preload("res://assets/ui/licence/scarf.png")
const LEAF := preload("res://assets/ui/licence/leaf.png")
const SHADOW := preload("res://assets/ui/licence/leaf_shadow.png")
const PLACE := Vector2(198, 76)  ## lewy górny róg obrazka Liścia, gdy leży na swoim śladzie
const HEART := Vector2(240, 128)  ## środek Liścia
const FADE_TIME := 0.7
const EMPTY_TIME := 1.7  ## tyle widać samo puste miejsce
const FALL_TIME := 2.4
const PIN_AT := EMPTY_TIME + FALL_TIME
const FLASH_TIME := 0.5
const TITLE_AT := PIN_AT + 0.7
const READY_AT := PIN_AT + 1.2
const HEIGHT := 190.0  ## skąd spływa Liść
const SWAY := 34.0
const SWINGS := 1.5
const LEVELS := 8.0  ## stopnie światła: pixel art bez gładkich przejść
const RAYS := 14
const RAY_LENGTH := 330.0
const RAY_SPEED := 0.1
const SPARKS := 40
const SPARK_LIFE := 1.6
const GRAVITY := 46.0
const GLINT_EVERY := 2.6
const GOLD := Color("ffe9a0")
const HINT_BLINK := 0.6
const TITLE_Y := 206.0
const SHAKE_TIME := 0.18
const LETTERBOX := 16.0

var _time := 0.0
var _pinned := false
var _picture := Control.new()
var _title: Label
var _hint: Label
var _sparks: Array[Dictionary] = []  # speed, size


static func present(parent: Node) -> void:
	var moment := PinMoment.new()
	moment.name = "PinMoment"
	parent.add_child(moment)
	await moment._closed
	var tween := moment.create_tween()
	tween.tween_property(moment._picture, "modulate:a", 0.0, FADE_TIME)
	await tween.finished
	moment.queue_free()


## Gdzie jest Liść względem swojego miejsca w chwili `time`: kołysze się coraz mniej i ląduje dokładnie na zerze.
static func leaf_offset(time: float) -> Vector2:
	var left := 1.0 - clampf((time - EMPTY_TIME) / FALL_TIME, 0.0, 1.0)
	return Vector2(sin(left * TAU * SWINGS) * SWAY * left, -HEIGHT * left * left).round()


func _ready() -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_picture.size = SCREEN
	_picture.modulate.a = 0.0
	_picture.draw.connect(_paint)
	add_child(_picture)
	_picture.create_tween().tween_property(_picture, "modulate:a", 1.0, FADE_TIME)
	_title = _label(tr("ITEM_LEAF"), TITLE_Y, UiStyle.TITLE_FONT_SIZE, HORIZONTAL_ALIGNMENT_CENTER)
	_hint = _label(">", SCREEN.y - 22.0, UiStyle.FONT_SIZE, HORIZONTAL_ALIGNMENT_RIGHT)
	for i in SPARKS:
		_sparks.append({speed = Vector2.UP.rotated(randf_range(-PI, PI)) * randf_range(30.0, 150.0), size = randi_range(1, 3)})


func _process(delta: float) -> void:
	_time += delta
	if not _pinned and _time >= PIN_AT:
		_pinned = true
		Sound.play(&"equip")
		Sound.play(&"level_up")
	_title.modulate.a = clampf((_time - TITLE_AT) / 0.3, 0.0, 1.0)
	_hint.visible = _time > READY_AT and fmod(_time, HINT_BLINK * 2.0) < HINT_BLINK
	_picture.queue_redraw()


## Bierze klawisze przed oknami pod spodem.
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		return
	get_viewport().set_input_as_handled()
	if _time > READY_AT and (event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel")):
		set_process_input(false)
		Sound.play(&"confirm")
		_closed.emit()


func _paint() -> void:
	var since := _time - PIN_AT
	var shake := Vector2(roundf(sin(since * 90.0)), 0) if since > 0.0 and since < SHAKE_TIME else Vector2.ZERO
	_picture.draw_rect(Rect2(Vector2.ZERO, SCREEN), Color.BLACK)
	_picture.draw_texture(SCARF, shake)
	if _time > EMPTY_TIME:
		var offset := leaf_offset(_time)
		var height := -offset.y
		if height > 0.0:
			_picture.draw_texture(SHADOW, PLACE + Vector2(offset.x * 0.6 + height * 0.22, height * 0.12 + 2.0).round(),
					Color(1, 1, 1, _stepped(0.45 - height / HEIGHT * 0.35)))
		else:
			_picture.draw_texture(SHADOW, PLACE + shake + Vector2(3, 3), Color(1, 1, 1, 0.5))
		if since > 0.0:
			_paint_rays(since)
		_picture.draw_texture(LEAF, PLACE + offset + shake)
	if since > 0.0:
		_paint_sparks(since)
		_paint_glint(since)
		if since < FLASH_TIME:
			_picture.draw_rect(Rect2(Vector2.ZERO, SCREEN), Color(1.0, 0.97, 0.85, _stepped(1.0 - since / FLASH_TIME)))
	for y: float in [0.0, SCREEN.y - LETTERBOX]:
		_picture.draw_rect(Rect2(0, y, SCREEN.x, LETTERBOX), Color.BLACK)


func _paint_rays(since: float) -> void:
	var grown := 1.0 - pow(1.0 - clampf(since / 0.6, 0.0, 1.0), 3.0)
	if grown < 0.05:
		return
	for i in RAYS:
		var dir := Vector2.UP.rotated(TAU * i / RAYS + _time * RAY_SPEED)
		var side := dir.orthogonal() * RAY_LENGTH * 0.09
		var tip := HEART + dir * RAY_LENGTH * grown
		_picture.draw_colored_polygon(PackedVector2Array([HEART, tip + side, tip - side]), Color(GOLD, 0.10 + 0.05 * (i % 2)))


func _paint_sparks(since: float) -> void:
	if since > SPARK_LIFE:
		return
	for spark in _sparks:
		var at: Vector2 = HEART + spark.speed * since + Vector2(0, GRAVITY * since * since)
		_picture.draw_rect(Rect2(at.round(), Vector2.ONE * spark.size), Color(GOLD, _stepped(1.0 - since / SPARK_LIFE)))


## Gwiazdka światła, która co chwilę zapala się na brzegu Liścia.
func _paint_glint(since: float) -> void:
	var phase := fmod(since, GLINT_EVERY)
	if phase > 0.5:
		return
	var arm := roundf(sin(phase / 0.5 * PI) * 9.0)
	var at := HEART + Vector2(-15, -24)
	_picture.draw_rect(Rect2(at - Vector2(arm, 0), Vector2(arm * 2.0 + 1.0, 1)), Color.WHITE)
	_picture.draw_rect(Rect2(at - Vector2(0, arm), Vector2(1, arm * 2.0 + 1.0)), Color.WHITE)
	_picture.draw_rect(Rect2(at - Vector2.ONE, Vector2.ONE * 3.0), Color.WHITE)


static func _stepped(alpha: float) -> float:
	return ceilf(clampf(alpha, 0.0, 1.0) * LEVELS) / LEVELS


func _label(text: String, y: float, font_size: int, align: HorizontalAlignment) -> Label:
	var label := UiStyle.make_label(text, UiStyle.COLOR_HIGHLIGHT)
	UiStyle.add_outline(label, 8)
	label.add_theme_font_size_override("font_size", font_size)
	label.horizontal_alignment = align
	label.position = Vector2(16, y)
	label.size.x = SCREEN.x - 32
	_picture.add_child(label)
	return label
