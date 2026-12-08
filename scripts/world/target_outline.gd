class_name TargetOutline
extends Node2D
## Złoty obrys wokół widocznych sprite'ów obiektu. Wchodzi do obiektu pod jego grafikę,
## więc widać go tylko na zewnątrz kształtu, a to, co zasłania obiekt, zasłania też obrys.


## Dodaje obrys do `target` (przed pierwszym sprite'em, czyli nad cieniem) i go zwraca.
static func attach(target: Node2D) -> TargetOutline:
	var outline := TargetOutline.new()
	var first := -1
	for child in target.get_children():
		var sprite := child as Sprite2D
		if sprite == null or not sprite.visible or sprite.texture == null:
			continue
		first = sprite.get_index() if first < 0 else first
		outline.add_child(_outline_of(sprite))
	target.add_child(outline)
	if first >= 0:
		target.move_child(outline, first)
	return outline


static func _outline_of(sprite: Sprite2D) -> Sprite2D:
	var result := Sprite2D.new()
	result.texture = ImageTexture.create_from_image(
			SpriteOutline.of(sprite.texture.get_image(), UiStyle.COLOR_HIGHLIGHT))
	result.centered = false
	result.flip_h = sprite.flip_h
	result.position = sprite.position + sprite.offset - Vector2.ONE * SpriteOutline.WIDTH
	if sprite.centered:
		result.position -= sprite.texture.get_size() / 2.0
	return result
