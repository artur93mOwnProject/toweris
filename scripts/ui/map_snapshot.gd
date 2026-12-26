class_name MapSnapshot
extends SubViewport
## Obraz całej mapy w skali 1:1: kafelki, malowany teren i obiekty (MapObject) w obecnym stanie, bez bohatera,
## potworów i efektów. Renderowany raz, przy otwarciu mapy.

const PAINTED: Array[StringName] = [&"Painting", &"PlacePainting", &"LivingWater"]  ## malowany teren i żywa woda nad kafelkami

var world_size := Vector2i.ZERO

var _map: Node


func _init(map: Node, ground: TileMapLayer) -> void:
	_map = map
	world_size = ground.get_used_rect().end * Grid.TILE_SIZE
	size = world_size
	disable_3d = true
	canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST


func _ready() -> void:
	var content := Node2D.new()
	add_child(content)
	for child in _map.get_children():
		if child is TileMapLayer or (child is Sprite2D and child.name in PAINTED):
			content.add_child(child.duplicate())
	var objects := Node2D.new()
	objects.y_sort_enabled = true
	content.add_child(objects)
	for child in _map.get_children():
		if child is MapObject and not child.is_queued_for_deletion():
			var copy := Node2D.new()
			copy.position = child.position
			objects.add_child(copy)
			_copy_sprites(child, copy, Transform2D.IDENTITY)
	render_target_update_mode = SubViewport.UPDATE_ONCE


func _copy_sprites(from: Node, into: Node2D, offset: Transform2D) -> void:
	for child in from.get_children():
		if not child is Node2D or not child.visible:
			continue
		var local: Transform2D = offset * (child as Node2D).transform
		if child is Sprite2D:
			var sprite := Sprite2D.new()
			for property in ["texture", "centered", "offset", "flip_h", "flip_v", "hframes", "vframes", "frame",
					"region_enabled", "region_rect"]:
				sprite.set(property, child.get(property))
			sprite.transform = local
			into.add_child(sprite)
		_copy_sprites(child, into, local)
