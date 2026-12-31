class_name LeafGift
extends Sprite2D
## Liść Hanataki, który przechodzi z rąk do rąk w scence: leci łukiem nad głowę obdarowanej osoby i tam zostaje,
## także gdy ta idzie. Rusza się w pauzie świata.

const PICTURE := preload("res://assets/items/leaf_pin.png")
const FLY_TIME := 0.55
const ARC := 14.0  ## piksele w najwyższym punkcie lotu
const OVER_HEAD := Vector2(0, -40)
const BOB_TIME := 1.6
const FADE_TIME := 0.25
const LAYER := 20

var _time := 0.0


func _init() -> void:
	texture = PICTURE
	z_index = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	_time += delta
	offset.y = roundf(sin(_time * TAU / BOB_TIME))


## Leci nad głowę `person` i dalej idzie razem z nią.
func fly_to(person: Node2D) -> void:
	await fly_over(person.global_position + OVER_HEAD)
	reparent(person)


## Leci do punktu mapy `target`.
func fly_over(target: Vector2) -> void:
	if get_parent() is not FloorMap:
		reparent(get_tree().current_scene)
	Sound.play(&"swing")
	var from := global_position
	var tween := create_tween()
	tween.tween_method(func(t: float) -> void:
		global_position = (from.lerp(target, t) + Vector2.UP * sin(t * PI) * ARC).round(), 0.0, 1.0, FLY_TIME).set_trans(Tween.TRANS_SINE)
	await tween.finished


func vanish() -> void:
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, FADE_TIME)
	tween.tween_callback(queue_free)
