class_name Breathing
extends RefCounted
## Oddech potwora: sprite powoli rozpłaszcza się (szerszy i niższy) i wraca do kształtu.
## Skala działa wokół punktu węzła, a ten stoi u stóp potwora, więc stopy zostają na ziemi.

const PERIOD := 2.4  ## sekundy na jeden oddech


## Skala w fazie oddechu `phase` (0..1): 0 i 1 = zwykły kształt, 0.5 = najbardziej rozpłaszczony o `amount`.
static func scale_at(phase: float, amount: float) -> Vector2:
	var swell := (1.0 - cos(phase * TAU)) / 2.0 * amount
	return Vector2(1.0 + swell, 1.0 - swell)


## Zaczyna oddech węzła `target` (pętla). `amount` 0 = bez oddechu; zwraca null.
static func start(target: Node2D, amount: float) -> Tween:
	if amount <= 0.0:
		return null
	var tween := target.create_tween().set_loops()
	tween.tween_method(func(phase: float) -> void: target.scale = scale_at(phase, amount), 0.0, 1.0, PERIOD)
	return tween
