class_name GuestFighter
extends Fighter
## Sojusznik, który wpada w środku walki (BattleGuest). Jest tak szybki, że widać za nim tylko smugi.

const TRAIL_GAP := 0.03  ## co tyle sekund zostaje smuga
const TRAIL_TIME := 0.22
const TRAIL_COLOR := Color(0.45, 0.65, 1.0, 0.7)

var _since_trail := 0.0


func _ready() -> void:
	_look = frames
	_start_walk_cycle()
	_stand()


func _process(delta: float) -> void:
	if not _moving:
		return
	_since_trail += delta
	if _since_trail >= TRAIL_GAP:
		_since_trail = 0.0
		_leave_trail()


## Niebieska kopia postaci zostaje w miejscu i znika.
func _leave_trail() -> void:
	var ghost := Sprite2D.new()
	ghost.name = "Trail"
	ghost.texture = _sprite.texture
	ghost.offset = _sprite.offset
	ghost.modulate = TRAIL_COLOR
	ghost.top_level = true
	ghost.z_index = z_index - 1
	add_child(ghost, true)
	ghost.global_position = global_position.round()
	var tween := ghost.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(ghost, "modulate:a", 0.0, TRAIL_TIME)
	tween.tween_callback(ghost.queue_free)
