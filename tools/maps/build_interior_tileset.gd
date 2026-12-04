extends SceneTree
## Buduje tileset wnętrz (scenes/world/interior_tileset.tres) z kafelków Ninja Adventure:
## każda kratka 16×16 z jakimkolwiek widocznym pikselem staje się kafelkiem (meble wielokratkowe
## składamy z pojedynczych kafelków). Kolejność źródeł = stałe w RoomBuilder.
##
## Uruchomienie: godot --headless --path . --script res://tools/maps/build_interior_tileset.gd

const TILESET_PATH := "res://scenes/world/interior_tileset.tres"
const TEXTURES := [
	"res://assets/tiles/TilesetInteriorFloor.png",  # 0: podłogi
	"res://assets/tiles/TilesetWallSimple.png",  # 1: ramy ścian
	"res://assets/tiles/TilesetElement.png",  # 2: meble i drobiazgi
	"res://assets/tiles/TilesetBed.png",  # 3: łóżka
]


func _initialize() -> void:
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(Grid.TILE_SIZE, Grid.TILE_SIZE)
	for path: String in TEXTURES:
		tileset.add_source(_atlas(load(path)))
	var err := ResourceSaver.save(tileset, TILESET_PATH)
	assert(err == OK, "Nie zapisano tilesetu")
	print("Zapisano ", TILESET_PATH)
	quit()


func _atlas(texture: Texture2D) -> TileSetAtlasSource:
	var source := TileSetAtlasSource.new()
	source.texture = texture
	source.texture_region_size = Vector2i(Grid.TILE_SIZE, Grid.TILE_SIZE)
	var image := texture.get_image()
	for y in image.get_height() / Grid.TILE_SIZE:
		for x in image.get_width() / Grid.TILE_SIZE:
			var region := Rect2i(Vector2i(x, y) * Grid.TILE_SIZE, Vector2i.ONE * Grid.TILE_SIZE)
			if not image.get_region(region).is_invisible():
				source.create_tile(Vector2i(x, y))
	return source
