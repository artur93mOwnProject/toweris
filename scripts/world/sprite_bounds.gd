class_name SpriteBounds
extends RefCounted
## Prostokąt tego, co naprawdę widać z obiektu mapy (widoczne sprite'y bez przezroczystych marginesów),
## żeby znaczniki i dymki ustawiały się przy każdej postaci i przedmiocie bez ręcznych poprawek.

const DEFAULT := Rect2(-8, -24, 16, 24)  ## gdy obiekt nie ma sprite'a


static func of(node: Node) -> Rect2:
	var result := Rect2()
	for child in node.get_children():
		var sprite := child as Sprite2D
		if sprite == null or not sprite.visible or sprite.texture == null:
			continue
		var used := Rect2(sprite.texture.get_image().get_used_rect())
		used.position += sprite.position + sprite.offset
		if sprite.centered:
			used.position -= sprite.texture.get_size() / 2.0
		result = used if result.size == Vector2.ZERO else result.merge(used)
	return DEFAULT if result.size == Vector2.ZERO else result
