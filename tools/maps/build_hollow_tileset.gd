extends SceneTree
## Buduje TileSet sztolni (scenes/world/hollow_tileset.tres) z arkuszy przemalowanych przez
## tools/art/build_hollow_art.py. Układ kafelków jest taki sam jak w plenerze, więc pasują te same wzorce.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_hollow_tileset.gd

## Numery źródeł jak w TerrainMapBuilder: 0 droga, 1 woda, 2 korzeń.
const SHEETS: Array[String] = ["hollow_path", "hollow_water", "hollow_root"]


func _initialize() -> void:
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i.ONE * Grid.TILE_SIZE
	for id in SHEETS.size():
		var source := TileSetAtlasSource.new()
		source.texture = load("res://assets/tiles/%s.png" % SHEETS[id])
		source.texture_region_size = tileset.tile_size
		for y in source.texture.get_height() / Grid.TILE_SIZE:
			for x in source.texture.get_width() / Grid.TILE_SIZE:
				source.create_tile(Vector2i(x, y))
		tileset.add_source(source, id)
	ResourceSaver.save(tileset, HollowMapBuilder.HOLLOW_TILESET)
	print("Zapisano ", HollowMapBuilder.HOLLOW_TILESET)
	quit()
