extends Node
## Autoload „Game”: stan gry, który przeżywa zmianę piętra (drużyna z HP, poziomem i PD)
## oraz przejście między piętrami z wygaszeniem ekranu.

const FADE_TIME := 0.35
const NO_SPAWN := Vector2i(-1, -1)

var party: Array[Battler] = []
var spawn_cell := NO_SPAWN  # gdzie postawić bohatera na nowym piętrze (NO_SPAWN = miejsce ze sceny)
var changing_floor := false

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


func change_floor(scene_path: String, spawn: Vector2i) -> void:
	if changing_floor:
		return
	changing_floor = true
	get_tree().paused = true
	await _fade_to(1.0)
	spawn_cell = spawn
	get_tree().change_scene_to_file(scene_path)
	await get_tree().scene_changed
	get_tree().paused = false
	await _fade_to(0.0)
	changing_floor = false


func _fade_to(alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", alpha, FADE_TIME)
	await tween.finished
