class_name WalkAwayMoment
extends Node
## Zdarzenie, które czeka, aż bohater odejdzie od miejsca `spot` na `distance` kratek (np. dzwon odzywa się dopiero
## za jego plecami): dźwięk, drżenie ziemi i dialog, raz w grze. Uruchamia je FloorMap po każdym kroku bohatera.

const SHAKE_STRENGTH := 2  ## piksele
const SHAKE_STEPS := 14
const SHAKE_STEP_TIME := 0.06

signal started  ## zanim zacznie się dialog

@export var spot := Vector2i.ZERO
@export var distance := 3
@export var needs_flag := ""
@export var sets_flag := ""  ## ustawiana po dialogu; z nią zdarzenie już nie wraca
@export var sound := ""  ## pusta = cisza
@export var shakes := true  ## ziemia drży; false = samo spostrzeżenie (np. widok stolicy)
@export var lead_time := 0.0  ## tyle sekund świat stoi, zanim zacznie się dialog (widać, co się dzieje)
@export var dialogue: Dialogue


func _ready() -> void:
	add_to_group("walk_away_moments")
	assert(not sets_flag.is_empty(), "Zdarzenie bez flagi powtarzałoby się co krok")


## `has_flag`: funkcja (flag: String) -> bool, w grze Game.has_flag.
func is_due(hero_cell: Vector2i, has_flag: Callable) -> bool:
	var gap := (hero_cell - spot).abs()
	return maxi(gap.x, gap.y) >= distance and FlagGate.new(needs_flag, sets_flag).is_open(has_flag)


func play(hero: Hero) -> void:
	hero.release_keys()
	if not sound.is_empty():
		Sound.play(StringName(sound))
	var gap := spot - hero.cell
	hero.face(Vector2i(signi(gap.x), 0) if absi(gap.x) > absi(gap.y) else Vector2i(0, signi(gap.y)))
	if shakes:
		var camera := CameraDirector.new(get_viewport().get_camera_2d())
		camera.shake(CameraDirector.rumble(SHAKE_STRENGTH, SHAKE_STEPS), SHAKE_STEP_TIME)  # bez await: drży, gdy leci dialog
	started.emit()
	if lead_time > 0.0:
		get_tree().paused = true
		await get_tree().create_timer(lead_time).timeout
		get_tree().paused = false
	await DialogueService.play(dialogue)
	Game.set_flag(sets_flag)
