class_name WorldPainting
extends RefCounted
## Malowany wygląd mapy świata: kafelki zostają (kolizje, minimapa, krainy), ale widać obraz całego terenu
## z tools/art/paint_world.py, a na nim żywą wodę.
## Kolejność: build_world.gd -- --force (zapisuje układ), paint_world.py, --import i jeszcze raz build_world.gd.

const LAYOUT := "res://art/pixellab/world/paint/layout.json"
const PAINTING := "res://assets/world/painting.png"
const BARE := 0.7  ## taka część trawy na kratce góry = kratka wolna
const WATER_PICTURE := "res://art/pixellab/world/paint/water.png"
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
	_open_bare_grass(map)


## Kratki gór, na których malarz zostawił samą łąkę, przestają blokować: co wygląda na trawę, jest trawą.
static func _open_bare_grass(map: WorldMapBuilder) -> void:
	var picture := Image.load_from_file(ProjectSettings.globalize_path(PAINTING))
	for cell: Vector2i in map.obstacles.get_used_cells():
		if map.obstacles.get_cell_source_id(cell) != WorldChart.Terrain.CLIFF:
			continue
		var grass := 0
		for y in Grid.TILE_SIZE:
			for x in Grid.TILE_SIZE:
				var color := picture.get_pixelv(cell * Grid.TILE_SIZE + Vector2i(x, y))
				grass += int(color.g > color.r + 0.06 and color.g > color.b + 0.15)
		if grass > Grid.TILE_SIZE * Grid.TILE_SIZE * BARE:
			map.open_cell(cell)


## Żywa woda z maski malarza (nie z kafelków), bo oczko pod źródłem jest tylko na obrazie.
static func _add_water(map: WorldMapBuilder) -> void:
	var picture := Image.load_from_file(ProjectSettings.globalize_path(WATER_PICTURE))
	picture.convert(Image.FORMAT_L8)
	map.place_living_water(WaterMask.bake(picture.get_data(), picture.get_size()), WATER_MASK)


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
