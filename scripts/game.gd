extends Node
## Autoload „Game”: stan gry, który przeżywa zmianę mapy (drużyna z HP, poziomem, PD i ekwipunkiem,
## plecak, flagi fabularne) oraz przejście między mapami z wygaszeniem ekranu.

signal flag_set(flag: String)

const FADE_TIME := 0.35
const NO_SPAWN := Vector2i(-1, -1)

var party: Array[Battler] = []
var spawn_cell := NO_SPAWN  # gdzie postawić bohatera na nowej mapie (NO_SPAWN = miejsce ze sceny)
var spawn_facing := Vector2i.DOWN
var changing_map := false
var flags := {}  # flagi fabularne, np. "quest_firewood" (co już się wydarzyło)
var inventory := Inventory.new()  # plecak drużyny

var _fade: ColorRect


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_fade)


func has_flag(flag: String) -> bool:
	return flags.has(flag)


func set_flag(flag: String) -> void:
	flags[flag] = true
	flag_set.emit(flag)


func change_map(scene_path: String, spawn: Vector2i, facing := Vector2i.DOWN) -> void:
	if changing_map:
		return
	changing_map = true
	get_tree().paused = true
	await _fade_to(1.0)
	spawn_cell = spawn
	spawn_facing = facing
	get_tree().change_scene_to_file(scene_path)
	await get_tree().scene_changed
	get_tree().paused = false
	await _fade_to(0.0)
	changing_map = false


func _fade_to(alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", alpha, FADE_TIME)
	await tween.finished
