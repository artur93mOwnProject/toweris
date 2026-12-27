class_name CapitalScene
extends Node2D
## Ostatnia scenka dema: ulica stolicy przed egzaminem. Bohater dostrzega w tłumie Higana, a ten mija go bez słowa,
## już odmieniony (czerwone oko, czerwona żyłka na dłoni). Gracz tylko przewija rozmowy.
## Scenę buduje tools/maps/build_capital.gd.

const ARRIVAL := preload("res://data/dialogues/capital_arrival.tres")
const MEETING := preload("res://data/dialogues/capital_meeting.tres")
const VEIN := preload("res://data/dialogues/capital_vein.tres")
const FAREWELL := preload("res://data/dialogues/capital_farewell.tres")

const VIEW := Vector2(480, 270)
const FADE_TIME := 0.8
const FADE_LAYER := 50
const HERO_SPEED := 60.0  ## px/s, jak chód bohatera na mapie
const HIGAN_SPEED := 42.0  ## idzie powoli, jakby nikogo nie widział
const BEAT := 0.6  ## pauza między ujęciami
const CLOSE_UP := 3.0  ## zbliżenie na dłoń: całkowite, żeby piksele zostały równe
const CLOSE_UP_LIFT := Vector2(0, -26)  ## postacie niżej na ekranie, pod oknem dialogu
const OFF_SCREEN := 48.0

@export var hero_stop := Vector2.ZERO  ## gdzie bohater przystaje
@export var higan_stop := Vector2.ZERO  ## gdzie Higan zatrzymuje się obok niego

var _black: ColorRect

@onready var _hero: SceneActor = $Hero
@onready var _higan: SceneActor = $Higan
@onready var _camera: Camera2D = $Camera


func _ready() -> void:
	var layer := CanvasLayer.new()
	layer.layer = FADE_LAYER
	add_child(layer)
	_black = ColorRect.new()
	_black.color = Color.BLACK
	_black.size = VIEW
	layer.add_child(_black)
	_hero.add_to_group("hero")  # okno dialogu omija bohatera


## Cała scenka; na końcu ekran jest czarny.
func play() -> void:
	_camera.make_current()
	_fade(0.0)
	await _hero.run_to(hero_stop, HERO_SPEED, Fighter.WALK)
	await DialogueService.play(ARRIVAL)
	await _higan.run_to(higan_stop, HIGAN_SPEED, Fighter.WALK)
	_hero.face(Vector2i.RIGHT)
	await DialogueService.play(MEETING)
	_frame((hero_stop + higan_stop) / 2.0 + CLOSE_UP_LIFT, CLOSE_UP)
	await _pause(BEAT)
	await DialogueService.play(VEIN)
	_frame(VIEW / 2.0, 1.0)
	await _pause(BEAT)
	_hero.face.call_deferred(Vector2i.DOWN)
	await _higan.run_to(Vector2(higan_stop.x, VIEW.y + OFF_SCREEN), HIGAN_SPEED, Fighter.WALK)
	await _pause(BEAT)
	await DialogueService.play(FAREWELL)
	await _fade(1.0)


## Cięcie kamery bez przejazdu: ułamkowe powiększenie rozjechałoby piksele.
func _frame(center: Vector2, zoom: float) -> void:
	_camera.position = center.round()
	_camera.zoom = Vector2.ONE * zoom


func _pause(time: float) -> void:
	await get_tree().create_timer(time).timeout


func _fade(alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(_black, "color:a", alpha, FADE_TIME)
	await tween.finished
