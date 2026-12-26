class_name HollowMapBuilder
extends TerrainMapBuilder
## Jaskinia we wnętrzu korzenia: komory i tunele wycięte w litym drewnie. Wszystko poza nimi to korzeń,
## więc brzeg mapy zamyka się sam, a wychodzi się tylko tunelem.

const HOLLOW_TILESET := "res://scenes/world/hollow_tileset.tres"
const WATER_ID := 1  ## źródło hollow_water w tilesecie (build_hollow_tileset.gd)
const TUNNEL_WAVES := 0.3  ## jak mocno falują ściany komór


var floods: Array[Rect2i] = []  ## kratki zalewane przez zastawki (FloodZone); wodę i dno maluje paint_caves.py


func _init(map_name: String, map_size: Vector2i, seed_value := 1) -> void:
	super(map_name, map_size, seed_value)
	var tileset: TileSet = load(HOLLOW_TILESET)
	for layer: TileMapLayer in [ground, decor, obstacles]:
		layer.tile_set = tileset


## Wycina komory (`rooms`: [środek, półosie]) i tunele (listy wierzchołków) szerokie na `width`.
func carve(rooms: Array, tunnels: Array, width: float, noise: FastNoiseLite) -> void:
	var open := blobs(rooms, noise, TUNNEL_WAVES)
	for points: Array in tunnels:
		var typed: Array[Vector2i] = []
		typed.assign(points)
		for v: Vector2i in PathShape.cells_along(typed, width):
			open[v] = true
	add_terrain("root", TerrainShape.inverted(open, terrain_bounds()))


## Jeziorko na wierzchołkach `cells`, z dala od ścian i dróg.
func add_pool(cells: Dictionary) -> void:
	TerrainShape.keep_away(cells, _taken)
	_water.merge(cells)
	_taken.merge(cells)


## Kratki przejścia na krawędzi `side`: cała szerokość tunelu, nie tylko udeptana ścieżka (po namalowaniu ścian).
## `within` wybiera jeden z kilku tuneli na tej samej krawędzi (pusty = cała krawędź).
func open_edge(side: Vector2i, within := Rect2i()) -> Rect2i:
	var area := Rect2i()
	for c in _edge_cells(side):
		if not _solid.has(c) and (not within.has_area() or within.has_point(c)):
			area = area.merge(Rect2i(c, Vector2i.ONE)) if area.has_area() else Rect2i(c, Vector2i.ONE)
	return area


## Kratki podłogi, na których nic nie stoi (dla grzybków i kamieni).
func scatter(scene_path: String, chance: float) -> void:
	for y in size.y:
		for x in size.x:
			var c := Vector2i(x, y)
			if is_free(c) and not _decorated.has(c) and rng.randf() < chance:
				add_bridge_sprite_at(scene_path, c)
				_decorated[c] = true


## Układ dla malarza (CavePainting): `#` ściana, `~` woda, `.` podłoga.
func cell_rows() -> PackedStringArray:
	var rows := PackedStringArray()
	for y in size.y:
		var row := ""
		for x in size.x:
			var c := Vector2i(x, y)
			if _painted.has(c):  # kafelki korzenia; stojące rzeczy (ława, skrzynie) są na podłodze
				row += "#"
			else:
				row += "~" if ground.get_cell_source_id(c) == WATER_ID else "."
		rows.append(row)
	return rows


## Wierzchołki udeptanej ścieżki jako pary liczb.
func trail_vertices() -> Array:
	return _path.keys().map(func(v: Vector2i) -> Array: return [v.x, v.y])
