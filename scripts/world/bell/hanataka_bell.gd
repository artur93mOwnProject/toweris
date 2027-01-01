class_name HanatakaBell
extends Interactable
## Dzwon z drewna Hanataki: po uderzeniu kołysze się na ramie i puszcza fale dźwięku. Działa też w pauzie świata.

const FRAME_TIME := 0.055

var _sway: Tween

@onready var _body: AtlasTexture = ($Body as Sprite2D).texture
@onready var _waves: BellWaves = $Waves


func _ready() -> void:
	super()
	_show(BellSway.REST)


## Uderzenie o sile `power` (BellScore.power); 0 = dzwon ani drgnie.
func ring(power: int) -> void:
	if _sway:
		_sway.kill()
	_waves.burst(power)
	_sway = create_tween()
	for frame in BellSway.frames(power):
		_sway.tween_callback(_show.bind(frame))
		_sway.tween_interval(FRAME_TIME)
	_sway.tween_callback(_show.bind(BellSway.REST))


func _show(frame: int) -> void:
	_body.region.position.x = _body.region.size.x * frame
