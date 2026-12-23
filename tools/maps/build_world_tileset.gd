extends SceneTree
## Buduje kafelki mapy świata z zestawów PixelLab (art/pixellab/world/*_grass.png + .json): kopiuje arkusze
## do assets/tiles/, zapisuje wzorce (data/tiles/*_patterns.tres) i TileSet (scenes/world/world_tileset.tres).
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_world_tileset.gd
## (po pierwszym skopiowaniu arkuszy: godot --headless --path . --import i jeszcze raz)

const SOURCE_DIR := "res://art/pixellab/world/"
const TILES_DIR := "res://assets/tiles/"
const PATTERNS := "res://data/tiles/%s_patterns.tres"
const TILESET_PATH := "res://scenes/world/world_tileset.tres"
const PATH_SHEET := "res://assets/tiles/grass_path.png"


func _initialize() -> void:
	var sheets: Array[String] = [PATH_SHEET]
	for terrain: String in WorldMapBuilder.TERRAINS:
		var sheet := TILES_DIR + terrain + "_grass.png"
		DirAccess.copy_absolute(SOURCE_DIR + terrain + "_grass.png", sheet)
		sheets.append(sheet)
		_save_patterns(terrain)
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i.ONE * Grid.TILE_SIZE
	for i in sheets.size():
		if not ResourceLoader.exists(sheets[i]):
			push_error("Najpierw --import: %s" % sheets[i])
			quit(1)
			return
		var source := TileSetAtlasSource.new()
		source.texture = load(sheets[i])
		source.texture_region_size = tileset.tile_size
		for y in source.texture.get_height() / Grid.TILE_SIZE:
			for x in source.texture.get_width() / Grid.TILE_SIZE:
				source.create_tile(Vector2i(x, y))
		tileset.add_source(source, i)
	ResourceSaver.save(tileset, TILESET_PATH)
	print("Zapisano ", TILESET_PATH)
	quit()


func _save_patterns(terrain: String) -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SOURCE_DIR + terrain + "_grass.json"))
	var found: Array = []  # [ile konkretnych pól, wzorzec, kafelek]
	for tile: Dictionary in data["tileset_data"]["tiles"]:
		var pattern := PackedInt32Array()
		var rows: Variant = tile["pattern_4x4"]
		for row: Array in (rows.values() if rows is Dictionary else rows):
			for value: float in row:
				pattern.append(int(value))
		var box: Dictionary = tile["bounding_box"]
		var fixed := Array(pattern).filter(func(v: int) -> bool: return v != WangPatterns.ANY).size()
		found.append([fixed, pattern, Vector2i(int(box["x"]), int(box["y"])) / Grid.TILE_SIZE])
	found.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var result := WangPatterns.new()
	for entry: Array in found:
		result.patterns.append(entry[1])
		result.atlas.append(entry[2])
		result.tall = result.tall or (entry[1] as PackedInt32Array).has(WangPatterns.WALL)
	result.describes_low = terrain in WorldMapBuilder.LOW_TERRAINS
	ResourceSaver.save(result, PATTERNS % terrain)
	print(terrain, ": ", found.size(), " wzorców", " (wysoki)" if result.tall else "")
