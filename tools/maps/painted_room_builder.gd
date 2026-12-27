class_name PaintedRoomBuilder
extends RefCounted
## Buduje mapę z pokoju namalowanego w PixelLab (grafiki w assets/rooms/<pokój>/, rozpakowane
## przez tools/art/extract_room.py). Tło to cały obraz pokoju pocięty na kafelki 16 px (warstwa Ground);
## ściany to te same kafelki w warstwie Obstacles (blokują ruch). Meble stają nad tłem jako MapObject
## z tą samą grafiką co na obrazie, więc wyglądają identycznie, a bohater chowa się za nimi (sortowanie po Y).

const SOURCE := 0
const MAP_OBJECT_SCRIPT := "res://scripts/world/map_object.gd"
const INTERACTABLE_SCRIPT := "res://scripts/world/interactable.gd"

var map: MapBuilder
var _dir: String
var _cells: Array[Vector2i] = []  # kratki z obrazem pokoju (bez przezroczystej skały wokół)


## Tworzy zestaw kafelków z obrazu pokoju `<dir>/room.png` i zapisuje go w `tileset_path`.
static func save_tileset(dir: String, tileset_path: String) -> void:
	var texture: Texture2D = load(dir.path_join("room.png"))
	var source := TileSetAtlasSource.new()
	source.texture = texture
	source.texture_region_size = Vector2i.ONE * Grid.TILE_SIZE
	for c in _picture_cells(texture):
		source.create_tile(c)
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i.ONE * Grid.TILE_SIZE
	tileset.add_source(source, SOURCE)
	var err := ResourceSaver.save(tileset, tileset_path)
	assert(err == OK, "Nie zapisano zestawu kafelków %s" % tileset_path)


## Rozmiar mapy w kratkach dla obrazu pokoju.
static func map_size(dir: String) -> Vector2i:
	var texture: Texture2D = load(dir.path_join("room.png"))
	return Vector2i(texture.get_size()) / Grid.TILE_SIZE


static func _picture_cells(texture: Texture2D) -> Array[Vector2i]:
	var image := texture.get_image()
	var cells: Array[Vector2i] = []
	for y in image.get_height() / Grid.TILE_SIZE:
		for x in image.get_width() / Grid.TILE_SIZE:
			var region := image.get_region(Rect2i(Vector2i(x, y) * Grid.TILE_SIZE, Vector2i.ONE * Grid.TILE_SIZE))
			if not region.is_invisible():
				cells.append(Vector2i(x, y))
	return cells


func _init(map_builder: MapBuilder, dir: String) -> void:
	map = map_builder
	_dir = dir
	_cells = _picture_cells(load(dir.path_join("room.png")))


## Maluje tło; ściany (kratki poza `walkable_px`) i kratki `blocked` (np. dziura schodów) blokują ruch.
func paint(walkable_px: Array[Rect2i], blocked: Array[Vector2i] = []) -> void:
	var floor := {}
	for rect in walkable_px:
		for c in RoomLayout.cells_inside(rect):
			floor[c] = true
	for c in _cells:
		map.ground.set_cell(c, SOURCE, c)
		if not floor.has(c) or blocked.has(c):
			map.obstacles.set_cell(c, SOURCE, c)


## Stawia meble z `<dir>/pieces.json`; `footprints`: nazwa mebla -> kratki, które blokuje (kratki mapy);
## `talks`: nazwa mebla -> Talk, gdy da się go obejrzeć klawiszem akcji.
func add_pieces(footprints: Dictionary, talks := {}) -> void:
	var pieces: Array = JSON.parse_string(FileAccess.get_file_as_string(_dir.path_join("pieces.json")))
	for piece: Dictionary in pieces:
		var piece_name: String = piece["name"]
		assert(footprints.has(piece_name), "Brak footprintu mebla %s" % piece_name)
		_add_piece(piece_name, Vector2i(int(piece["x"]), int(piece["y"])), footprints[piece_name], talks.get(piece_name))


func _add_piece(piece_name: String, top_left_px: Vector2i, cells: Rect2i, talk: Resource) -> void:
	var obj := Node2D.new()
	obj.name = piece_name.to_pascal_case()
	obj.set_script(load(INTERACTABLE_SCRIPT if talk else MAP_OBJECT_SCRIPT))
	if talk:
		obj.set("talk", talk)
	var cell := RoomLayout.piece_cell(cells)
	obj.set("footprint", RoomLayout.piece_footprint(cells))
	obj.position = Grid.to_position(cell)
	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	sprite.texture = load(_dir.path_join("pieces").path_join(piece_name + ".png"))
	sprite.centered = false
	sprite.offset = RoomLayout.sprite_offset(top_left_px, cell)
	obj.add_child(sprite)
	map.root.add_child(obj)
	obj.owner = map.root
	sprite.owner = map.root
