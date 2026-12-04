class_name PixelEllipse
extends RefCounted
## Elipsa w pikselach jako lista poziomych pasków (bez wygładzania), np. cień pod postacią.
## Paski są względem środka elipsy; każdy ma wysokość 1 px.


## Paski elipsy o rozmiarze `size` (szerokość × wysokość w pikselach), środek w (0, 0).
static func rows(size: Vector2i) -> Array[Rect2i]:
	var result: Array[Rect2i] = []
	if size.x <= 0 or size.y <= 0:
		return result
	var radius := Vector2(size) / 2.0
	for row in size.y:
		var dy := (row + 0.5 - radius.y) / radius.y  # środek wiersza, od -1 do 1
		var half := roundi(radius.x * sqrt(maxf(0.0, 1.0 - dy * dy)))
		if half <= 0:
			continue
		result.append(Rect2i(-half, row - size.y / 2, half * 2, 1))
	return result
