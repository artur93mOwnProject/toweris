class_name HitMotion
extends RefCounted
## Ruchy efektów trafienia w walce, zawsze o całe piksele: podskok liczby obrażeń (jak w FF),
## wstrząs ekranu i odrzut trafionego.

const NUMBER_RISE := 10  ## o ile pikseli liczba wyskakuje nad postać
const NUMBER_BOUNCE := 3  ## drugi, mały podskok po opadnięciu
const NUMBER_TIME := 0.5  ## sekundy podskoków; potem liczba stoi i znika


## Wysokość liczby (piksele w górę) w chwili `t` sekund: wyskok, opadnięcie, mały podskok, spoczynek.
static func number_height(t: float) -> int:
	var p := clampf(t / NUMBER_TIME, 0.0, 1.0)
	if p < 0.6:
		return roundi(NUMBER_RISE * 4.0 * (p / 0.6) * (1.0 - p / 0.6))  # parabola 0 → RISE → 0
	var q := (p - 0.6) / 0.4
	return roundi(NUMBER_BOUNCE * 4.0 * q * (1.0 - q))


## Przesunięcia ekranu przy wstrząsie o sile `strength` px: na boki na zmianę, coraz słabiej, na końcu 0.
static func shake_offsets(strength: int) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for s in range(strength, 0, -1):
		result.append(Vector2i(s, 0))
		result.append(Vector2i(-s, 0))
	result.append(Vector2i.ZERO)
	return result


## Odrzut trafionego: kilka pikseli w stronę, w którą leci cios (`toward`: kierunek od atakującego do celu).
static func knockback(toward: Vector2, strong: bool) -> Vector2i:
	return Vector2i((toward.normalized() * (4.0 if strong else 2.0)).round())
