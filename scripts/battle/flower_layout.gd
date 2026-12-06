class_name FlowerLayout
extends RefCounted
## Rozstawienie płatków wokół środka kwiatu bez sceny (do testów): każdy płatek stoi tak, żeby jego
## najbliższy środkowi piksel był zawsze GAP pikseli od brzegu środka, bez względu na kształt płatka
## (wąski, szeroki, krzywy) i kierunek. Kształt to lista nieprzezroczystych pikseli względem środka tekstury.


## Środki nieprzezroczystych pikseli obrazu `image` względem środka obrazu (piksele).
static func opaque_offsets(image: Image, alpha_limit := 0.5) -> PackedVector2Array:
	var result := PackedVector2Array()
	var half := Vector2(image.get_size()) / 2.0
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x, y).a >= alpha_limit:
				result.append(Vector2(x + 0.5, y + 0.5) - half)
	return result


## Jak daleko kształt `shape` sięga od swojego środka w stronę `dir` (wektor jednostkowy), z połową piksela
## na brzeg; 0 dla pustego kształtu.
static func reach(shape: PackedVector2Array, dir: Vector2) -> float:
	var best := -INF
	for p in shape:
		best = maxf(best, p.dot(dir))
	return best + 0.5 if best > -INF else 0.0


## Środek tekstury płatka o kształcie `petal` w kierunku `dir` od środka kwiatu: brzeg płatka `gap` pikseli
## od brzegu środka kwiatu o kształcie `center` (pozycje względem środka kwiatu).
static func petal_offset(petal: PackedVector2Array, center: PackedVector2Array, dir: Vector2, gap: float) -> Vector2:
	return dir * (reach(center, dir) + gap + reach(petal, -dir))
