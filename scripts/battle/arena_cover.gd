class_name ArenaCover
extends RefCounted
## Na czas walki drzewa i obiekty mapy, których grafika nachodzi na pas areny (np. korona drzewa rosnącego
## tuż pod nią), stają się półprzezroczyste, żeby nikt nie wyglądał, jakby stał na drzewie. Obiekty
## (MapObject) dostają przezroczystość, a kafelki z warstw przeszkód przechodzą na czas walki do
## półprzezroczystej kopii warstwy; restore() oddaje wszystko na miejsce (kolizje w walce i tak stoją).

const ALPHA := 0.3

var _objects: Array[Node2D] = []
var _ghosts := {}  # TileMapLayer (warstwa mapy) -> TileMapLayer (półprzezroczysta kopia)
var _moved := {}  # TileMapLayer -> Array[Vector2i] kratki przeniesione do kopii


## Zasłaniające `stage` (prostokąt w pikselach mapy) obiekty z grupy blockers i kafelki z warstw `layers`
## znikają do ALPHA w `tween` (równoległym).
func cover(tree: SceneTree, layers: Array[TileMapLayer], stage: Rect2, tween: Tween) -> void:
	for node in tree.get_nodes_in_group("blockers"):
		var sprite := (node as Node).get_node_or_null("Sprite") as Sprite2D
		if node is MapObject and sprite and (sprite.get_global_transform() * sprite.get_rect()).intersects(stage):
			tween.tween_property(node, "modulate:a", ALPHA, BattleBackdrop.FADE_TIME)
			_objects.append(node)
	for layer in layers:
		var cells := _covering_cells(layer, stage)
		if cells.is_empty():
			continue
		var ghost := layer.duplicate() as TileMapLayer
		ghost.clear()
		ghost.collision_enabled = false
		layer.add_sibling(ghost)
		for cell in cells:
			ghost.set_cell(cell, layer.get_cell_source_id(cell), layer.get_cell_atlas_coords(cell), layer.get_cell_alternative_tile(cell))
			layer.erase_cell(cell)
		_ghosts[layer] = ghost
		_moved[layer] = cells
		tween.tween_property(ghost, "modulate:a", ALPHA, BattleBackdrop.FADE_TIME)


func restore() -> void:
	for node in _objects:
		if is_instance_valid(node):
			node.modulate.a = 1.0
	for layer: TileMapLayer in _ghosts:
		var ghost: TileMapLayer = _ghosts[layer]
		for cell: Vector2i in _moved[layer]:
			layer.set_cell(cell, ghost.get_cell_source_id(cell), ghost.get_cell_atlas_coords(cell), ghost.get_cell_alternative_tile(cell))
		ghost.queue_free()
	_objects.clear()
	_ghosts.clear()
	_moved.clear()


## Kratki warstwy, których narysowany kafelek (z przesunięciem texture_origin) nachodzi na `stage`.
static func _covering_cells(layer: TileMapLayer, stage: Rect2) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for cell in layer.get_used_cells():
		var source := layer.tile_set.get_source(layer.get_cell_source_id(cell)) as TileSetAtlasSource
		if source == null:
			continue
		var atlas := layer.get_cell_atlas_coords(cell)
		var data := source.get_tile_data(atlas, layer.get_cell_alternative_tile(cell))
		var size := Vector2(source.get_tile_texture_region(atlas).size)
		var middle := layer.to_global(layer.map_to_local(cell)) - Vector2(data.texture_origin)
		if Rect2(middle - size / 2.0, size).intersects(stage):
			result.append(cell)
	return result
