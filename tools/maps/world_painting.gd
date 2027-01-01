class_name WorldPainting
extends RefCounted
## Malowany wygląd mapy świata: kafelki zostają (kolizje, minimapa, krainy), ale widać obraz całego terenu
## z tools/art/paint_world.py, a na nim żywą wodę.
## Kolejność: build_world.gd -- --force (zapisuje układ), paint_world.py, --import i jeszcze raz build_world.gd.

const LAYOUT := "res://art/pixellab/world/paint/layout.json"
const PAINTING := "res://assets/world/painting.png"
const CELLS := "res://art/pixellab/world/paint/cells.json"  ## malarz: które kratki otworzyć, a które zająć
const WATER_PICTURE := "res://art/pixellab/world/paint/water.png"
const WATER_MATERIAL := "res://data/materials/world_sea.tres"  ## jak living_water, ale z szelfem i głębią otwartego morza
const WATER_MASK := "res://data/water/world.res"


## Zapisuje układ dla malarza i ubiera mapę w gotowy obraz (gdy już jest).
static func dress(map: WorldMapBuilder, roots: Array, road: Array) -> void:
	_save_layout(map, roots, road)
	if not ResourceLoader.exists(PAINTING):
		push_warning("Brak %s: uruchom tools/art/paint_world.py, --import i generator jeszcze raz" % PAINTING)
		return
	_add_water(map)
	var painting := Sprite2D.new()
	painting.name = "Painting"
	painting.texture = load(PAINTING)
	painting.centered = false
	map.root.add_child(painting)
	map.root.move_child(painting, map.obstacles.get_index() + 1)
	painting.owner = map.root
	map.obstacles.self_modulate.a = 0.0
	_follow_picture(map)


## Obraz mówi prawdę o przejściach: kratki gór, na których malarz zostawił samą ziemię, przestają blokować,
## a kratki zajęte przez rysunek (góry, mesy, stolica w dalszych krainach) blokują.
static func _follow_picture(map: WorldMapBuilder) -> void:
	var cells: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CELLS))
	for cell: Array in cells["open"]:
		map.open_cell(Vector2i(cell[0], cell[1]))
	for cell: Array in cells["block"]:
		map.block_cell(Vector2i(cell[0], cell[1]), WorldChart.Terrain.CLIFF)


## Żywa woda z maski malarza (nie z kafelków), bo oczko pod źródłem jest tylko na obrazie.
static func _add_water(map: WorldMapBuilder) -> void:
	var picture := Image.load_from_file(ProjectSettings.globalize_path(WATER_PICTURE))
	picture.convert(Image.FORMAT_L8)
	map.place_living_water(WaterMask.bake(picture.get_data(), picture.get_size(), 1), WATER_MASK, Vector2.INF, WATER_MATERIAL)


static func _save_layout(map: WorldMapBuilder, roots: Array, road: Array) -> void:
	var ground: Array = []
	var solid: Array = []
	for y in map.size.y:
		for x in map.size.x:
			var c := Vector2i(x, y)
			var tile := map.ground.get_cell_atlas_coords(c)
			ground.append([map.ground.get_cell_source_id(c), tile.x, tile.y])
			solid.append(map.obstacles.get_cell_source_id(c))
	var data := {"size": [map.size.x, map.size.y], "sheets": ["grass_path"] + TerrainMapBuilder.TERRAINS.map(
			func(terrain: String) -> String: return terrain + "_grass"), "ground": ground, "solid": solid,
			"roots": roots.map(func(root: Array) -> Array: return [_pairs(root[0]), root[1], root[2]]), "road": _pairs(road)}
	var file := FileAccess.open(LAYOUT, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))


static func _pairs(points: Array) -> Array:
	return points.map(func(p: Variant) -> Array: return [p.x, p.y])
