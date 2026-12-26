extends Node
## Autoload „Controls”: pad obok klawiatury. Lewa gałka działa jak cztery klawisze ruchu (Stick), a podpowiedzi
## na ekranie pokazują przyciski tego, czego gracz użył ostatnio (ControlNames).

signal device_changed

const ACTIONS: Dictionary[Vector2i, StringName] = {
	Vector2i.UP: &"move_up", Vector2i.DOWN: &"move_down", Vector2i.LEFT: &"move_left", Vector2i.RIGHT: &"move_right",
}
const FULLSCREEN_KEY := KEY_F11
const TOUCHED := 0.5  ## słabsze drgnięcie gałki nie przełącza podpowiedzi na pada

var _stick := Stick.new()
var _tilt := Vector2.ZERO


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.joy_connection_changed.connect(_on_joy_connection_changed)


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		_use_pad(false)
		if event.keycode == FULLSCREEN_KEY and event.pressed and not event.echo:
			SettingRows.change(SettingRows.Setting.SCREEN, 1)
	elif event is InputEventJoypadButton:
		_use_pad(true)
	elif event is InputEventJoypadMotion:
		if absf(event.axis_value) >= TOUCHED:
			_use_pad(true)
		if event.axis == JOY_AXIS_LEFT_X or event.axis == JOY_AXIS_LEFT_Y:
			_tilt[0 if event.axis == JOY_AXIS_LEFT_X else 1] = event.axis_value
			_steer()
			get_viewport().set_input_as_handled()  # menu dostaje tylko gotowy kierunek


func _use_pad(pad: bool) -> void:
	if ControlNames.pad != pad:
		ControlNames.pad = pad
		device_changed.emit()


func _steer() -> void:
	var before := _stick.direction
	if not _stick.update(_tilt):
		return
	_send(before, false)
	_send(_stick.direction, true)


## Odłączony pad nie może zostawić bohatera w marszu.
func _on_joy_connection_changed(_device: int, connected: bool) -> void:
	if not connected:
		_tilt = Vector2.ZERO
		_steer()
		_use_pad(false)


func _send(direction: Vector2i, pressed: bool) -> void:
	if direction == Vector2i.ZERO:
		return
	var event := InputEventAction.new()
	event.action = ACTIONS[direction]
	event.pressed = pressed
	Input.parse_input_event(event)
