class_name SpriteOutline
extends RefCounted
## Obrys grafiki: obraz o piksel większy z każdej strony, w którym są tylko piksele stykające się
## (bokiem) z widocznym kształtem. Rysuje go TargetOutline.

const WIDTH := 1
const SIDES: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]


static func of(source: Image, color: Color) -> Image:
	var size := source.get_size() + Vector2i.ONE * WIDTH * 2
	var result := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y in size.y:
		for x in size.x:
			var pixel := Vector2i(x, y) - Vector2i.ONE * WIDTH
			if not _filled(source, pixel) and SIDES.any(func(side: Vector2i) -> bool: return _filled(source, pixel + side)):
				result.set_pixel(x, y, color)
	return result


static func _filled(image: Image, pixel: Vector2i) -> bool:
	return Rect2i(Vector2i.ZERO, image.get_size()).has_point(pixel) and image.get_pixelv(pixel).a > 0.5
