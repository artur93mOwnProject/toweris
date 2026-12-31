class_name PlaceSign
extends Node2D
## Nazwa miejsca, do którego można wejść z mapy świata (Erabara, Kohaku): pojawia się, gdy bohater jest blisko
## (poza walką i dialogiem),
## a złota strzałka pod nią kołysze się nad wejściem. Miejsca bez podpisu są tylko do oglądania.

const FULL := 5.0  ## bliżej niż tyle kratek: podpis w pełni widoczny
const NONE := 8.0  ## dalej: nie widać go wcale
const PLATE := Vector2(7, 2)  ## tabliczka z papieru jak okienka gry: margines z boku i odstęp od strzałki
const ARROW: Array[Vector2] = [Vector2(-4, 0), Vector2(4, 0), Vector2(0, 5)]
const ARROW_GAP := 2.0
const SWAY := 0.5  ## sekund: co tyle strzałka przeskakuje o piksel
const ORDER := 50  ## nad drzewami i bohaterem

@export var place_key := ""
@export var lift := 40  ## ile pikseli nad kratką wejścia wisi podpis

var _hero: Hero
var _time := 0.0
var _low := false


func _ready() -> void:
	z_index = ORDER
	process_mode = Node.PROCESS_MODE_ALWAYS  # w walce i dialogu (świat w pauzie) podpis ma zniknąć
	_hero = get_parent().get_node_or_null("Hero") as Hero
	var label := UiStyle.make_label(tr(place_key))
	var size := label.get_minimum_size()
	var plate := UiStyle.make_panel(Rect2(-roundf(size.x / 2.0) - PLATE.x, -lift - size.y - PLATE.y, size.x + PLATE.x * 2.0, size.y))
	label.position = Vector2(PLATE.x, -1.0)
	plate.add_child(label)
	add_child(plate)


func _process(delta: float) -> void:
	if _hero == null:
		return
	modulate.a = alpha_at(_hero.position.distance_to(position) / Grid.TILE_SIZE)
	visible = modulate.a > 0.0 and not get_tree().paused
	_time += delta
	var low := fmod(_time, SWAY * 2.0) >= SWAY
	if low != _low:
		_low = low
		queue_redraw()


func _draw() -> void:
	var top := Vector2(0, -lift + ARROW_GAP + float(_low))
	var points := PackedVector2Array(ARROW.map(func(p: Vector2) -> Vector2: return p + top))
	for step: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		draw_colored_polygon(Transform2D(0.0, step) * points, UiStyle.COLOR_INK)
	draw_colored_polygon(points, UiStyle.COLOR_HIGHLIGHT)


## Widoczność podpisu (0–1) w odległości `distance` kratek.
static func alpha_at(distance: float) -> float:
	return 1.0 - smoothstep(FULL, NONE, distance)
