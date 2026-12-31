class_name BellWaves
extends Node2D
## Fale dźwięku wokół dzwonu: rozchodzące się pierścienie z całych pikseli; przy najmocniejszym uderzeniu sypie się kurz.

const START := Vector2(26, 20)  ## półosie nowej fali
const SPEED := 90.0  ## piksele na sekundę
const FLATNESS := 0.72  ## wysokość fali względem szerokości
const THICKNESS := Vector2(2, 2)
const LIFE := 0.9
const GAP := 0.16  ## odstęp między falami
const COLOR := Color("ffe9a8")
const DUST_POWER := 4
const DUST := 40
const DUST_AREA := Rect2(-150, -80, 300, 20)
const DUST_LIFE := 1.6
const DUST_COLOR := Color("d9c4a0")

var _time := INF
var _waves := 0
var _dust: Array[Vector3] = []  # x, y, prędkość spadania


func burst(power: int) -> void:
	_time = 0.0
	_waves = power
	_dust.clear()
	if power >= DUST_POWER:
		for i in DUST:
			_dust.append(Vector3(randf_range(DUST_AREA.position.x, DUST_AREA.end.x), randf_range(DUST_AREA.position.y, DUST_AREA.end.y), randf_range(40.0, 110.0)))
	set_process(true)


func _ready() -> void:
	set_process(false)


func _process(delta: float) -> void:
	_time += delta
	set_process(_time < maxf(LIFE + GAP * _waves, DUST_LIFE))
	queue_redraw()


func _draw() -> void:
	for i in _waves:
		var age := _time - i * GAP
		if age <= 0.0 or age >= LIFE:
			continue
		var fade := ceilf((1.0 - age / LIFE) * 4.0) / 4.0  # gaśnie skokami, jak w pixel arcie
		_ring(START + Vector2(1.0, FLATNESS) * SPEED * age, Color(COLOR, 0.75 * fade))
	if _time < DUST_LIFE:
		for grain in _dust:
			draw_rect(Rect2(Vector2(grain.x, grain.y + grain.z * _time).round(), Vector2.ONE), DUST_COLOR)


func _ring(radius: Vector2, color: Color) -> void:
	var points := int(radius.x * 5.0)
	var drawn := {}
	for i in points:
		var at := (Vector2.from_angle(TAU * i / points) * radius / THICKNESS).round() * THICKNESS
		if not drawn.has(at):
			drawn[at] = true
			draw_rect(Rect2(at, THICKNESS), color)
