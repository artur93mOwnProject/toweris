class_name DarkNoon
extends StagedScene
## Haczyk na początku gry [?]: zaraz po wyjęciu siekiery słońce gaśnie na jeden oddech i tylko wokół bohatera
## zostaje ciepłe światło. Nic nie tłumaczy; to pierwszy ślad Zaćmienia. Węzeł siedzi w scenie pieńka.

const TRIGGER := "axe_taken"
const DONE := "dark_noon_seen"
const SHADER := preload("res://shaders/noon_dark.gdshader")
const DARK: Dialogue = preload("res://data/dialogues/noon_dark.tres")
const LIGHT: Dialogue = preload("res://data/dialogues/noon_light.tres")
const OVERLAY_LAYER := 5  ## nad mapą, pod oknem dialogu
const FALL_TIME := 0.9
const HOLD := 0.8
const CHEST := Vector2(0, -18)  ## środek światła nad stopami bohatera


func _ready() -> void:
	super()
	Game.flag_set.connect(_on_flag_set)


## Czy scenka ma się zagrać po fladze `flag`.
static func starts_on(flag: String, has_flag: Callable) -> bool:
	return flag == TRIGGER and not has_flag.call(DONE)


func _on_flag_set(flag: String) -> void:
	if not starts_on(flag, Game.has_flag) or hero() == null:
		return
	Game.set_flag(DONE)
	perform(_play)


func _play() -> void:
	hero().release_keys()
	var overlay := CanvasLayer.new()
	overlay.layer = OVERLAY_LAYER
	var sheet := ColorRect.new()
	sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
	var look := ShaderMaterial.new()
	look.shader = SHADER
	look.set_shader_parameter("screen", hero().get_viewport_rect().size)
	look.set_shader_parameter("center", hero().get_global_transform_with_canvas().origin + CHEST)
	sheet.material = look
	overlay.add_child(sheet)
	add_child(overlay)
	Sound.play(&"roots")
	await _fade(look, 0.0, 1.0)
	await wait(HOLD)
	await DialogueService.play(DARK)
	await _fade(look, 1.0, 0.0)
	overlay.queue_free()
	await DialogueService.play(LIGHT)


func _fade(look: ShaderMaterial, from: float, to: float) -> void:
	var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_method(func(value: float) -> void: look.set_shader_parameter("strength", value), from, to, FALL_TIME)
	await tween.finished
