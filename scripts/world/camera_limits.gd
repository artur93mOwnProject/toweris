class_name CameraLimits
extends RefCounted
## Granice kamery dla mapy: kamera nie wychodzi poza mapę. Mapa mniejsza niż ekran (np. pokój)
## jest wyśrodkowana, a wokół niej widać czarne tło.


## Granice w pikselach dla mapy `map` (piksele) przy ekranie `view`: co najmniej rozmiar ekranu,
## powiększone po równo z obu stron.
static func fit(map: Rect2i, view: Vector2i) -> Rect2i:
	var grow := (view - map.size).max(Vector2i.ZERO)
	var before := grow / 2
	return Rect2i(map.position - before, map.size + grow)
