class_name VillageMapBuilder
extends WangMapBuilder
## Mapa wioski: do trawy i ścieżek (WangMapBuilder) dodaje strumień z kafelków Wang trawa ↔ woda.
## Strumień to zbiór wierzchołków siatki, jak ścieżka. Każda kratka z choć jednym rogiem w wodzie
## jest przeszkodą (woda rysowana także w warstwie Obstacles), więc nie ma dziur na brzegach;
## przez strumień da się przejść tylko po mostku (`carve_bridge`).

const VILLAGE_TILESET := "res://scenes/world/village_tileset.tres"
const WATER_WANG := preload("res://data/tiles/grass_path_wang.tres")  # ten sam układ 4×4 co trawa ↔ ścieżka
const WATER_SOURCE := 1

var _water := {}  # wierzchołki wody


func _init(map_name: String, map_size: Vector2i, seed_value := 1) -> void:
	super(map_name, map_size, seed_value)
	var tileset: TileSet = load(VILLAGE_TILESET)
	ground.tile_set = tileset
	decor.tile_set = tileset
	obstacles.tile_set = tileset


## Strumień: dla każdego rzędu wierzchołków `x_by_row(y)` to lewy wierzchołek, woda ma `width` wierzchołków szerokości.
func add_stream(x_by_row: Callable, width: int) -> void:
	for y in size.y + 1:
		for dx in width:
			var v := Vector2i(x_by_row.call(y) + dx, y)
			if v.x >= 0 and v.x <= size.x:
				_water[v] = true


## Owalny plac (rynek) o środku `center` i półosiach `radius` (wierzchołki siatki), z ziemi jak ścieżka.
func add_plaza(center: Vector2i, radius: Vector2i) -> void:
	for y in range(center.y - radius.y, center.y + radius.y + 1):
		for x in range(center.x - radius.x, center.x + radius.x + 1):
			var d := Vector2(float(x - center.x) / radius.x, float(y - center.y) / radius.y)
			if d.length() <= 1.0:
				_path[Vector2i(x, y)] = true


## Staw o środku `center` i półosiach `radius` (wierzchołki siatki): woda jak strumień, blokuje ruch.
func add_pond(center: Vector2i, radius: Vector2i) -> void:
	for y in range(center.y - radius.y, center.y + radius.y + 1):
		for x in range(center.x - radius.x, center.x + radius.x + 1):
			var d := Vector2(float(x - center.x) / radius.x, float(y - center.y) / radius.y)
			if d.length() <= 1.0:
				_water[Vector2i(x, y)] = true


func is_water(cell: Vector2i) -> bool:
	return WangTiles.mask_at(cell, _water) != 0


## Podłoże: kratki przy wodzie z kafelków wody (w Obstacles też, bo blokują), reszta jak w WangMapBuilder.
func paint_ground() -> void:
	super()
	for y in size.y:
		for x in size.x:
			var c := Vector2i(x, y)
			if is_water(c):
				var tile := WATER_WANG.tile_for(c, _water)
				ground.set_cell(c, WATER_SOURCE, tile)
				obstacles.set_cell(c, WATER_SOURCE, tile)
				_blocked[c] = true
				_solid[c] = true


## Mostek nad wodą na kratkach `area`: woda zostaje na grafice, ale można po niej przejść.
func carve_bridge(area: Rect2i) -> void:
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			var c := Vector2i(x, y)
			obstacles.erase_cell(c)
			_solid.erase(c)


## Grafika mostku (zwykły obiekt bez kolizji) wyrównana do `area`; stoi o rząd wyżej, więc bohater zawsze jest nad nią.
func add_bridge_sprite(scene_path: String, area: Rect2i) -> void:
	var bridge: Node2D = (load(scene_path) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	root.add_child(bridge)
	bridge.owner = root
	bridge.position = Grid.to_position(area.position + Vector2i(area.size.x / 2, -1))


func is_free(cell: Vector2i) -> bool:
	return super(cell) and not is_water(cell)
