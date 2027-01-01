class_name HiganCellar
extends Node2D
## Haczyk na koniec dema [?]: gracz (i tylko gracz) widzi, gdzie zniknęli Suzu i Torika. Stoją w komorze pod
## korzeniami, oplątani pnączami, a światło ich bloomów spływa do czerwonej lilii Higana; potem gaśnie wszystko poza lilią.
## Składana z gotowych grafik (tymczasowo, art/TODO.md).

const DIALOGUE: Dialogue = preload("res://data/dialogues/higan_cellar.tres")
const CAVE := preload("res://assets/world/labyrinth_3_terrain.png")
const HIGAN := preload("res://assets/sprites/higan_2/south.png")
const SUZU := preload("res://assets/sprites/candidates/teal_boy_south.png")
const TORIKA := preload("res://assets/sprites/npc_hooded/south.png")
const VINE := Color(0.16, 0.3, 0.17)
const PETAL := preload("res://assets/objects/camp/red_petal.png")
const VIEW := Vector2(480, 270)
const ZOOM := 2.0
const CHAMBER := Rect2(392, 190, 240, 135)  ## komora strażnika na obrazie labiryntu 3
const DIM := Color(0.5, 0.45, 0.65)
const DRAINED := Color(0.6, 0.62, 0.72)  ## kto traci bloom, szarzeje
const SUZU_AT := Vector2(128, 146)
const TORIKA_AT := Vector2(352, 146)
const HIGAN_AT := Vector2(240, 122)
const LILY_AT := Vector2(240, 54)
const SUZU_LIGHT := Color(0.45, 0.95, 0.85)
const TORIKA_LIGHT := Color(1.0, 0.8, 0.35)
const MOTE_EVERY := 0.16
const MOTE_TIME := 1.5
const FADE_TIME := 1.2
const ECLIPSE_TIME := 2.4

var _veil: ColorRect
var _mote_wait := 0.0
var _draining := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # światło płynie także, gdy rozmowa wstrzymuje świat
	_build()
	set_process(false)


## Cała scenka: rozjaśnienie, rozmowa przy spływającym świetle, zaćmienie.
func play() -> void:
	modulate = Color.BLACK
	_draining = true
	set_process(true)
	await _tween(self, "modulate", Color.WHITE, FADE_TIME)
	await DialogueService.play(DIALOGUE)
	Sound.play(&"roots")
	await _tween(_veil, "color:a", 1.0, ECLIPSE_TIME)
	_draining = false
	await _tween(self, "modulate", Color.BLACK, FADE_TIME)


func _process(delta: float) -> void:
	_mote_wait -= delta
	if not _draining or _mote_wait > 0.0:
		return
	_mote_wait = MOTE_EVERY
	_send_mote(SUZU_AT, SUZU_LIGHT)
	_send_mote(TORIKA_AT, TORIKA_LIGHT)


func _build() -> void:
	var cave := _sprite(CAVE, VIEW / 2.0, DIM)
	cave.region_enabled = true
	cave.region_rect = CHAMBER
	_sprite(SUZU, SUZU_AT, DRAINED)
	_sprite(TORIKA, TORIKA_AT, DRAINED)
	_bind(SUZU_AT)
	_bind(TORIKA_AT)
	_veil = ColorRect.new()
	_veil.color = Color(0.02, 0.0, 0.04, 0.0)
	_veil.size = VIEW
	_veil.z_index = 2
	add_child(_veil)
	_sprite(HIGAN, HIGAN_AT, Color.WHITE)
	for turn in 4:  # lilia pajęcza z czterech płatków
		var petal := _sprite(PETAL, LILY_AT + Vector2.from_angle(turn * PI / 2.0) * 12.0, Color.WHITE)
		petal.rotation = turn * PI / 2.0
		petal.z_index = 3


func _sprite(texture: Texture2D, at: Vector2, tint: Color) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.position = at
	sprite.scale = Vector2.ONE * ZOOM
	sprite.modulate = tint
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
	return sprite


## Pnącza w poprzek więźnia.
func _bind(at: Vector2) -> void:
	for height: float in [6.0, 24.0]:
		var vine := ColorRect.new()
		vine.color = VINE
		vine.size = Vector2(52, 4)
		vine.position = at + Vector2(-26, height)
		add_child(vine)


## Drobina światła płynie łukiem od śpiącego do lilii.
func _send_mote(from: Vector2, light: Color) -> void:
	var mote := ColorRect.new()
	mote.color = light
	mote.size = Vector2(4, 4)
	mote.z_index = 3
	add_child(mote)
	var bend := Vector2((from.x + LILY_AT.x) / 2.0, LILY_AT.y - 20.0) + Vector2(randf_range(-14, 14), randf_range(-10, 10))
	var tween := mote.create_tween()
	tween.tween_method(func(t: float) -> void:
		mote.position = (from.lerp(bend, t).lerp(bend.lerp(LILY_AT, t), t) / ZOOM).round() * ZOOM, 0.0, 1.0, MOTE_TIME)
	tween.tween_callback(mote.queue_free)


func _tween(target: Object, property: String, value: Variant, time: float) -> void:
	var tween := create_tween()
	tween.tween_property(target, property, value, time)
	await tween.finished
