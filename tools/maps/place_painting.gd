class_name PlacePainting
extends RefCounted
## Ściana korzenia Hanataki i skały na mapach miejsc: kafelki trzymają kolizje, a widać korę z tools/art/paint_places.py,
## tę samą co na mapie świata (WorldPainting).
## Kolejność: generator mapy (zapisuje układ), paint_places.py, --import i jeszcze raz generator.

const LAYOUT := "res://art/pixellab/world/places/%s_layout.json"
const PAINTING := "res://assets/world/%s_terrain.png"
const WATER_PICTURE := "res://art/pixellab/world/places/%s_water.png"
const FALL := "res://assets/world/%s_fall.png"
const TIER_MARGIN := 4
const FALL_FRAMES := 4
const FALL_FPS := 9.0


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


## Źródło wmalowane w korzeń: żywa woda z maski malarza (rzeka razem z oczkiem) i spadający słup wody w `fall_px`.
static func add_spring(map: TerrainMapBuilder, map_name: String, mask_path: String, fall_px: Vector2) -> void:
	var sheet := FALL % map_name
	if not ResourceLoader.exists(sheet):
		push_warning("Brak %s: uruchom tools/art/paint_places.py" % sheet)
		return
	var picture := Image.load_from_file(ProjectSettings.globalize_path(WATER_PICTURE % map_name))
	picture.convert(Image.FORMAT_L8)
	map.place_living_water(WaterMask.bake(picture.get_data(), picture.get_size()), mask_path)
	var painting := map.root.get_node("PlacePainting")
	map.root.move_child(painting, map.obstacles.get_index() + 1)  # woda na korze, nie pod nią
	var fall := AnimatedSprite2D.new()
	fall.name = "SpringFall"
	fall.sprite_frames = _fall_frames(load(sheet))
	fall.centered = false
	fall.position = fall_px
	fall.autoplay = "default"
	map.root.add_child(fall)
	map.root.move_child(fall, painting.get_index() + 2)
	fall.owner = map.root


static func _fall_frames(sheet: Texture2D) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.set_animation_speed("default", FALL_FPS)
	var size := Vector2(sheet.get_width() / FALL_FRAMES, sheet.get_height())
	for i in FALL_FRAMES:
		var frame := AtlasTexture.new()
		frame.atlas = sheet
		frame.region = Rect2(Vector2(size.x * i, 0), size)
		frames.add_frame("default", frame)
	return frames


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
