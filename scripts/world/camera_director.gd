class_name CameraDirector
extends RefCounted
## Kamera mapy w scenkach (walka, zasadzka, później przerywniki): odczepia się od bohatera i stoi albo płynnie
## jedzie do punktu, trzęsie ekranem, a na końcu wraca pod bohatera. Działa też w pauzie świata.
## Bez kamery (null, np. w testach mapy) wszystkie polecenia nic nie robią.

const MOVE_TIME := 0.45  ## sekundy przejazdu do punktu
const NO_LIMITS := Rect2(-100000, -100000, 200000, 200000)  ## mapa bez granic, gdy nie ma kamery

var camera: Camera2D
var _mode := Node.PROCESS_MODE_INHERIT  # tryb kamery przed scenką
var _rest_offset := Vector2.ZERO  # przesunięcie ekranu bez wstrząsu
var _travel: Tween  # trwający przejazd (pozycja kamery)
var _rumble: Tween  # trwający wstrząs (przesunięcie ekranu); oba mogą iść naraz


func _init(map_camera: Camera2D) -> void:
	camera = map_camera
	if camera:
		_rest_offset = camera.offset


## Kamera przestaje iść za bohaterem (stoi, gdy on biega) i działa mimo pauzy świata.
func hold() -> void:
	if camera == null:
		return
	_mode = camera.process_mode
	camera.process_mode = Node.PROCESS_MODE_ALWAYS
	var at := camera.global_position
	camera.top_level = true
	camera.global_position = at


## Kamera wraca pod bohatera, bez resztek wstrząsu, w swoim dawnym trybie.
func release() -> void:
	if camera == null:
		return
	_travel = _stop(_travel)  # niedokończony przejazd odsunąłby kamerę od bohatera
	_rumble = _stop(_rumble)
	camera.top_level = false
	camera.position = Vector2.ZERO
	camera.offset = _rest_offset
	camera.process_mode = _mode


## Płynny przejazd, aż środek ekranu stanie w punkcie mapy `point` (najpierw hold()).
func move_to(point: Vector2, time := MOVE_TIME) -> void:
	if camera == null:
		return
	_travel = _restart(_travel)
	_travel.tween_property(camera, "global_position", point.round(), time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _travel.finished


## Wstrząs ekranu: kolejne przesunięcia `offsets` (piksele), każde przez `step_time` sekund.
## Rytm daje wołający: np. HitMotion.shake_offsets (gaśnie) albo rumble (równo, jak trzęsąca się ziemia).
func shake(offsets: Array[Vector2i], step_time: float) -> void:
	if camera == null:
		return
	_rumble = _restart(_rumble)
	camera.offset = _rest_offset  # nowy wstrząs od spokojnego ekranu, nie od połowy poprzedniego
	var tween := _rumble
	for offset in offsets:
		tween.tween_property(camera, "offset", _rest_offset + Vector2(offset), step_time)
	await tween.finished


## Czy kamera jeszcze jedzie albo się trzęsie.
func is_moving() -> bool:
	return _running(_travel) or _running(_rumble)


## Prostokąt mapy w pikselach (granice kamery bohatera).
func map_rect() -> Rect2:
	if camera == null:
		return NO_LIMITS
	var from := Vector2(camera.limit_left, camera.limit_top)
	return Rect2(from, Vector2(camera.limit_right, camera.limit_bottom) - from)


## Równy wstrząs: `steps` przesunięć o `strength` px na zmianę w prawo i w lewo, na końcu spokój.
static func rumble(strength: int, steps: int) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for i in steps:
		result.append(Vector2i(strength if i % 2 == 0 else -strength, 0))
	result.append(Vector2i.ZERO)
	return result


## Nowa animacja w miejsce `old` (stara stop), idzie także w pauzie (scenki zatrzymują świat).
## Przerwana animacja nie kończy swojego `await`, więc przerywać wolno tylko te, na które nikt nie czeka.
func _restart(old: Tween) -> Tween:
	_stop(old)
	return camera.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)


static func _stop(tween: Tween) -> Tween:
	if _running(tween):
		tween.kill()
	return null


static func _running(tween: Tween) -> bool:
	return tween != null and tween.is_valid() and tween.is_running()
