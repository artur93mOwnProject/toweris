class_name BirdFlock
extends Node2D
## Stado ptaków nad mapą świata: co jakiś czas przelatuje przez widok w luźnym kluczu, z cieniem na ziemi.
## Ptak to kilka pikseli w dwóch klatkach machania, więc lot jest tani i czysty w pikselach.

const REST := Vector2(9.0, 22.0)  ## sekund przerwy między przelotami (od, do)
const FIRST_REST := 3.0
const SPEED := Vector2(34.0, 8.0)  ## px/s w bok i najwyższy dryf w pionie
const MARGIN := 40.0  ## start i koniec lotu poza kadrem
const FLAP := 0.22  ## sekund na klatkę skrzydeł
const GLIDE := 5  ## co tyle machnięć ptak przez chwilę szybuje
const SHADOW_DROP := Vector2(14, 46)  ## leci wysoko, więc cień jest daleko
const SHADOW := Color(0.07, 0.14, 0.12, 0.22)
const ORDER := 60
const UP: Array[Vector2] = [Vector2(-3, -2), Vector2(-2, -1), Vector2(-1, 0), Vector2(0, 0), Vector2(1, 0), Vector2(2, -1), Vector2(3, -2)]
const DOWN: Array[Vector2] = [Vector2(-3, 1), Vector2(-2, 0), Vector2(-1, 0), Vector2(0, 0), Vector2(1, 0), Vector2(2, 0), Vector2(3, 1)]
const WING := Color("fdfdf8")
const TIP := Color("4a5570")

var _rest := FIRST_REST
var _time := 0.0
var _direction := 1.0
var _drift := 0.0
var _birds: Array[Vector2] = []  # miejsca w kluczu


func _ready() -> void:
	z_index = ORDER
	process_mode = Node.PROCESS_MODE_ALWAYS  # w walce i dialogu (świat w pauzie) stado znika z kadru


func _process(delta: float) -> void:
	visible = not get_tree().paused
	if not visible:
		return
	_time += delta
	if _birds.is_empty():
		_rest -= delta
		if _rest <= 0.0:
			_take_off(get_viewport().get_camera_2d())
		return
	position += Vector2(SPEED.x * _direction, _drift) * delta
	queue_redraw()
	var camera := get_viewport().get_camera_2d()
	var ahead := (position.x - camera.get_screen_center_position().x) * _direction
	if ahead > get_viewport_rect().size.x / 2.0 + MARGIN * 2.0:
		_birds.clear()
		_rest = randf_range(REST.x, REST.y)


func _take_off(camera: Camera2D) -> void:
	if camera == null:
		return
	var view := get_viewport_rect().size
	_direction = 1.0 if randf() < 0.5 else -1.0
	_drift = randf_range(-SPEED.y, SPEED.y)
	position = camera.get_screen_center_position() + Vector2(-_direction * (view.x / 2.0 + MARGIN), randf_range(-0.4, 0.2) * view.y)
	_birds = formation(randi_range(3, 6), _direction)


## Klucz `count` ptaków lecących w stronę `direction`: prowadzący z przodu, reszta na przemian po bokach.
static func formation(count: int, direction: float) -> Array[Vector2]:
	var places: Array[Vector2] = []
	for i in count:
		var row := (i + 1) / 2
		var side := 1.0 if i % 2 == 1 else -1.0
		places.append(Vector2(-direction * row * 10.0 - i % 3, side * row * 7.0 + i % 2 * 2))
	return places


## Czy ptak `index` ma w chwili `time` skrzydła u góry (każdy macha w swoim rytmie i czasem szybuje).
static func wings_up(time: float, index: int) -> bool:
	var beat := int(time / FLAP) + index * 3
	return beat % 2 == 0 and (beat / 2) % GLIDE != 0


func _draw() -> void:
	var snap := position.round() - position
	for i in _birds.size():
		var shape := UP if wings_up(_time, i) else DOWN
		for pixel in shape:
			draw_rect(Rect2(snap + _birds[i] + pixel + SHADOW_DROP, Vector2.ONE), SHADOW)
	for i in _birds.size():
		var shape := UP if wings_up(_time, i) else DOWN
		for pixel in shape:
			draw_rect(Rect2(snap + _birds[i] + pixel, Vector2.ONE), TIP if absf(pixel.x) > 2.0 else WING)
			draw_rect(Rect2(snap + _birds[i] + pixel + Vector2.DOWN, Vector2.ONE), Color(TIP, 0.55))
