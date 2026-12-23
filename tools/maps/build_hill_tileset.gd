extends SceneTree
## Buduje TileSet plenerów z piętrowymi górami (scenes/world/hill_tileset.tres) i wzorce kafelków góry
## (data/tiles/cliff_tall_patterns.tres). Arkusze gór składa wcześniej tools/art/build_cliff_tiles.py.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_hill_tileset.gd

const METADATA := "res://art/pixellab/cliff_tall/cliff_tall.json"
const KINDS := {"lower": WangPatterns.LOW, "upper": WangPatterns.HIGH, "transition": WangPatterns.WALL}
const CORNERS := {"NW": 5, "NE": 6, "SW": 9, "SE": 10}  ## miejsca rogów kratki we wzorcu 4×4
const WATERFALL_SHEET := "res://assets/tiles/waterfall.png"
const FALL_FRAMES := 8
const FALL_FPS := 12.0
const SHEETS := {
	0: "res://assets/tiles/grass_path.png",
	1: "res://assets/tiles/sea_grass.png",
	2: "res://assets/tiles/root_grass.png",  # ściana korzenia (Kohaku), ten sam numer co na mapie świata
	HillMapBuilder.HILL_SOURCE: "res://assets/tiles/cliff_tall.png",
	HillMapBuilder.VINE_SOURCE: "res://assets/tiles/cliff_vines.png",
}


func _initialize() -> void:
	_save_patterns()
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i.ONE * Grid.TILE_SIZE
	for id: int in SHEETS:
		var source := TileSetAtlasSource.new()
		source.texture = load(SHEETS[id])
		source.texture_region_size = tileset.tile_size
		for y in source.texture.get_height() / Grid.TILE_SIZE:
			for x in source.texture.get_width() / Grid.TILE_SIZE:
				source.create_tile(Vector2i(x, y))
		tileset.add_source(source, id)
	tileset.add_source(_waterfall_source(), HillMapBuilder.FALL_SOURCE)
	ResourceSaver.save(tileset, HillMapBuilder.HILL_TILESET)
	print("Zapisano ", HillMapBuilder.HILL_TILESET)
	quit()


## Kafelki wodospadu są animowane: klatki leżą w poziomie co FALL_COLUMNS kafelków.
func _waterfall_source() -> TileSetAtlasSource:
	var source := TileSetAtlasSource.new()
	source.texture = load(WATERFALL_SHEET)
	source.texture_region_size = Vector2i.ONE * Grid.TILE_SIZE
	for kind: int in HillMapBuilder.Fall.values():
		for x in HillMapBuilder.FALL_COLUMNS:
			var tile := Vector2i(x, kind)
			source.create_tile(tile)
			source.set_tile_animation_separation(tile, Vector2i(HillMapBuilder.FALL_COLUMNS - 1, 0))
			source.set_tile_animation_frames_count(tile, FALL_FRAMES)
			source.set_tile_animation_speed(tile, FALL_FPS)
	return source


func _save_patterns() -> void:
	var result := WangPatterns.new()
	result.tall = true
	result.wall_rows = HillMapBuilder.WALL_ROWS
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(METADATA))
	for tile: Dictionary in data["tileset_data"]["tiles"]:
		var pattern := PackedInt32Array()
		pattern.resize(WangPatterns.SIDE * WangPatterns.SIDE)
		pattern.fill(WangPatterns.ANY)
		for corner: String in CORNERS:
			pattern[CORNERS[corner]] = KINDS[tile["corners"][corner]]
		result.patterns.append(pattern)
		result.atlas.append(Vector2i(int(tile["bounding_box"]["x"]), int(tile["bounding_box"]["y"])) / Grid.TILE_SIZE)
	ResourceSaver.save(result, HillMapBuilder.HILL_PATTERNS)
	print("Wzorce góry: ", result.patterns.size())
