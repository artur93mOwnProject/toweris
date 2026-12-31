class_name ChimneySmoke
extends Node2D
## Dym z komina osady na mapie świata: kilka kłębków, które rosną, odpływają z wiatrem i rozwiewają się skokami.

const PUFFS := 4
const LIFE := 3.6  ## sekund od komina do zniknięcia
const RISE := 20.0
const WIND := 9.0
const STEPS_PER_SECOND := 8.0  ## jak żywa woda: ruch skacze, a nie płynie co klatkę
const TONES: Array[Color] = [Color("fbf6ea"), Color("dfe0e4"), Color("c3c9d6")]
const ORDER := 40

## Przesunięcie w czasie, żeby kominy nie dymiły równo.
@export var phase := 0.0

var _step := -1


func _ready() -> void:
	z_index = ORDER


func _process(_delta: float) -> void:
	var step := int(Time.get_ticks_msec() / 1000.0 * STEPS_PER_SECOND)
	if step != _step:
		_step = step
		queue_redraw()


## Kłębek `index`: x, y = miejsce względem komina, z = promień w pikselach (0 = już się rozwiał).
static func puff_at(time: float, index: int) -> Vector3:
	var life := fposmod(time / LIFE + float(index) / PUFFS, 1.0)
	return Vector3(roundf(WIND * life * life + sin(life * 7.0 + index)), -roundf(RISE * life), roundf(1.0 + sin(life * PI) * 1.6) if life < 0.92 else 0.0)


func _draw() -> void:
	for i in PUFFS:
		var puff := puff_at(_step / STEPS_PER_SECOND + phase, i)
		var tone := TONES[clampi(int(-puff.y / RISE * TONES.size()), 0, TONES.size() - 1)]
		var alpha := 1.0 + puff.y / RISE * 0.6
		_draw_disc(Vector2(puff.x, puff.y) + Vector2.DOWN, int(puff.z), Color(TONES[2], alpha * 0.8))
		_draw_disc(Vector2(puff.x, puff.y), int(puff.z), Color(tone, alpha))


func _draw_disc(center: Vector2, radius: int, color: Color) -> void:
	for y in range(-radius, radius + 1) if radius > 0 else range(0):
		var half := radius if absi(y) < radius else radius - 1
		draw_rect(Rect2(center.x - half, center.y + y, half * 2 + 1, 1), color)
