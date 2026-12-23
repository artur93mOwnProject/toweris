class_name LandmarkView
extends Node
## Gdy bohater podchodzi do Hanataki, kamera płynnie unosi się i pokazuje pień: im bliżej, tym więcej.
## Dziecko mapy świata. W walce kamera stoi nad areną (CameraDirector), więc wtedy nic nie robi.

const NEAR := 8.0  ## bliżej niż tyle kratek: pełne uniesienie
const FAR := 20.0  ## dalej: kamera zwyczajnie nad bohaterem
const LIFT := 88.0  ## pikseli w górę; bohater zostaje na ekranie, w dolnej części

const SPEED := 90.0  ## px/s: najszybsza zmiana uniesienia, żeby po walce kamera nie skoczyła

@export var landmark := Vector2i.ZERO

var _hero: Hero
var _camera: Camera2D
var _lift := -1.0  ## obecne uniesienie; -1 = mapa dopiero się otwiera, od razu na miejsce


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # po walce kamera wraca na miejsce jeszcze przed ruszeniem świata
	_hero = get_parent().get_node("Hero")
	_camera = _hero.get_node("Camera")


func _process(delta: float) -> void:
	if _camera.top_level:
		_lift = 0.0  # po walce CameraDirector oddaje kamerę dokładnie nad bohaterem
		return
	var target := lift_at(_hero.position.distance_to(Grid.to_position(landmark)) / Grid.TILE_SIZE)
	_lift = target if _lift < 0.0 else move_toward(_lift, target, SPEED * delta)
	_camera.position.y = -roundf(_lift)


## Uniesienie kamery (całe piksele) w odległości `distance` kratek.
static func lift_at(distance: float) -> float:
	return roundf(LIFT * (1.0 - smoothstep(NEAR, FAR, distance)))
