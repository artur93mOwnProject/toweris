class_name PlacePainting
extends RefCounted
## Ściana korzenia Hanataki i skały na mapach miejsc: kafelki trzymają kolizje, a widać korę z tools/art/paint_places.py,
## tę samą co na mapie świata (WorldPainting).
## Kolejność: generator mapy (zapisuje układ), paint_places.py, --import i jeszcze raz generator.

const LAYOUT := "res://art/pixellab/world/places/%s_layout.json"
const PAINTING := "res://assets/world/%s_terrain.png"
const TIER_MARGIN := 4


## `axes`: osie korzenia, wzdłuż których biegnie kora: [punkty w kratkach, szerokość na początku, na końcu].
static func dress(map: HillMapBuilder, map_name: String, axes: Array = []) -> void:
	_save_layout(map, map_name, axes)
	var path := PAINTING % map_name
	if not ResourceLoader.exists(path):
		push_warning("Brak %s: uruchom tools/art/paint_places.py, --import i generator jeszcze raz" % path)
		return
	var painting := Sprite2D.new()
	painting.name = "PlacePainting"
	painting.texture = load(path)
	painting.centered = false
	map.root.add_child(painting)
	map.root.move_child(painting, map.obstacles.get_index() + 1)
	painting.owner = map.root
	_raise_hangings(map, painting.get_index() + 1)


## Pnącza i wodospad to nadal kafelki: ich kopia leży na malowanej skale.
static func _raise_hangings(map: HillMapBuilder, index: int) -> void:
	var layer := TileMapLayer.new()
	layer.name = "Hangings"
	layer.tile_set = map.obstacles.tile_set
	for from: TileMapLayer in [map.obstacles, map.decor]:
		for c in from.get_used_cells():
			if from.get_cell_source_id(c) in [HillMapBuilder.VINE_SOURCE, HillMapBuilder.FALL_SOURCE]:
				layer.set_cell(c, from.get_cell_source_id(c), from.get_cell_atlas_coords(c))
	if layer.get_used_cells().is_empty():
		layer.free()
		return
	map.root.add_child(layer)
	map.root.move_child(layer, index)
	layer.owner = map.root



static func _save_layout(map: HillMapBuilder, map_name: String, axes: Array) -> void:
	var ground: Array = []
	var solid: Array = []
	for y in map.size.y:
		for x in map.size.x:
			var c := Vector2i(x, y)
			var tile := map.ground.get_cell_atlas_coords(c)
			ground.append([map.ground.get_cell_source_id(c), tile.x, tile.y])
			solid.append(map.obstacles.get_cell_source_id(c))
	var sheets := {}  # numery źródeł nie idą po kolei
	for i in map.ground.tile_set.get_source_count():
		var id := map.ground.tile_set.get_source_id(i)
		var source := map.ground.tile_set.get_source(id) as TileSetAtlasSource
		sheets[id] = source.texture.resource_path.trim_prefix("res://")
	var roots := axes.map(func(axis: Array) -> Array: return [
			axis[0].map(func(p: Vector2) -> Array: return [p.x, p.y]), axis[1], axis[2]])
	var file := FileAccess.open(LAYOUT % map_name, FileAccess.WRITE)
	file.store_string(JSON.stringify({"size": [map.size.x, map.size.y], "sheets": sheets, "ground": ground, "solid": solid, "roots": roots,
			"tiers": map.tier_rows(TIER_MARGIN)}))
