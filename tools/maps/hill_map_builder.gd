class_name HillMapBuilder
extends TerrainMapBuilder
## Plener z piętrowymi górami (staw, skałki): każde piętro to trawiasta półka ze skalną ścianą na 2 kratki,
## wyższe stoi na niższym i ma jaśniejszą trawę. Półki porastają drzewa i krzaki, ze ścian zwisają pnącza.
## Na góry nie da się wejść: wszystkie ich kratki blokują ruch.

const HILL_TILESET := "res://scenes/world/hill_tileset.tres"
const HILL_PATTERNS := "res://data/tiles/cliff_tall_patterns.tres"
const HILL_SOURCE := 10
const VINE_SOURCE := 11
const FALL_SOURCE := 12
const WALL_ROWS := 2
## Układ arkusza z tools/art/build_cliff_tiles.py: bloki [piętro][wariant] obok siebie.
const HILL_WAVES := 0.25  ## góry falują łagodniej niż inne tereny
const MAX_TIERS := 3
const VARIANTS := 4
const BLOCK_COLUMNS := 4
const VINES := 4
const SETTLE_PASSES := 6  ## przycinanie i wygładzanie piętra na zmianę
const SHELF_SCENES := ["tree_round", "tree_oak", "tree_young", "bush_round", "bush_round", "bush_wide", "rock",
		"flowers_white", "flowers_yellow", "grass_tuft", "grass_tuft"]

## Kawałki wodospadu = rzędy arkusza z tools/art/build_waterfall_tiles.py.
enum Fall { STREAM, LIP, MIDDLE, FOOT, SHORE }
const MIST_SCENE := "res://scenes/world/ambience/waterfall_mist.tscn"
const SPLASH_SCENE := "res://scenes/world/ambience/waterfall_splash.tscn"  ## krople tam, gdzie woda wpada do stawu
const RAINBOW_SCENE := "res://scenes/world/ambience/rainbow.tscn"
const FALL_COLUMNS := 4  ## środkowe 2 kratki to woda, boczne to kamienie i bryzgi

var _tiers: Array[Dictionary] = []  # wierzchołki wierzchu kolejnych pięter
var fall_mouth := Vector2i(-1, -1)  ## lewa kratka ujścia wodospadu do wody
var _falls := {}  # kratki wodospadu: bez roślin i pnączy


func _init(map_name: String, map_size: Vector2i, seed_value := 1) -> void:
	super(map_name, map_size, seed_value)
	var tileset: TileSet = load(HILL_TILESET)
	for layer: TileMapLayer in [ground, decor, obstacles]:
		layer.tile_set = tileset


## Kształty pięter z list kęp (jak `blobs`), od najniższego.
func tiers(specs: Array, noise: FastNoiseLite) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for spec: Array in specs:
		result.append(blobs(spec, noise, HILL_WAVES))
	return result


## Góry: `shapes` od najniższego piętra, każde to zbiór wierzchołków. Omijają drogi i tereny dodane wcześniej.
func add_hills(shapes: Array[Dictionary]) -> void:
	assert(shapes.size() <= MAX_TIERS, "Arkusz ma tylko %d piętra" % MAX_TIERS)
	for cells in shapes:
		if _tiers.is_empty():
			var above := _taken.duplicate()  # ściana sięga WALL_ROWS w dół, więc odstęp liczy się od jej stóp
			for row in range(1, WALL_ROWS + 1):
				for v: Vector2i in _taken:
					above[v + Vector2i.UP * row] = true
			TerrainShape.keep_away(cells, above)
			TerrainShape.smooth(cells, terrain_bounds())
		else:
			for i in SETTLE_PASSES:
				cells = TerrainShape.stacked(cells, _tiers.back(), WALL_ROWS)
				TerrainShape.smooth(cells, terrain_bounds())
		TerrainShape.drop_specks(cells, MIN_PATCH)
		_tiers.append(cells)
	_taken.merge(TerrainShape.with_wall(_tiers[0], WALL_ROWS))


## Piętra dla malarza skał (PlacePainting): rzędy wierzchołków 0/1 z zapasem `margin` poza mapą.
func tier_rows(margin: int) -> Array:
	return _tiers.map(func(cells: Dictionary) -> Array:
		return range(-margin, size.y + margin + 1).map(func(y: int) -> String:
			var row := ""
			for x in range(-margin, size.x + margin + 1):
				row += "1" if cells.has(Vector2i(x, y)) else "0"
			return row))


func paint_ground() -> void:
	super()
	var patterns: WangPatterns = load(HILL_PATTERNS)
	for tier in _tiers.size():
		for y in size.y:
			for x in size.x:
				var c := Vector2i(x, y)
				if patterns.covers(c, _tiers[tier]):
					_paint_hill(c, tier, patterns.tile_for(c, _tiers[tier]))


func _paint_hill(cell: Vector2i, tier: int, tile: Vector2i) -> void:
	if tile == WangPatterns.NONE:
		push_warning("Brak kafelka góry (piętro %d) na kratce %s" % [tier, cell])
		return
	var block := tier * VARIANTS + rng.randi() % VARIANTS
	var atlas := tile + Vector2i(block * BLOCK_COLUMNS, 0)
	ground.set_cell(cell, HILL_SOURCE, atlas)  # także pod przeszkodą, jak w TerrainMapBuilder._paint
	obstacles.set_cell(cell, HILL_SOURCE, atlas)
	_blocked[cell] = true
	_solid[cell] = true


## Kratka zamknięta kafelkiem przeszkody, bez zmiany podłoża (ścianę namalowano osobno, więc warstwę przeszkód się chowa).
func block_cell(cell: Vector2i) -> void:
	obstacles.set_cell(cell, HILL_SOURCE, Vector2i.ZERO)
	_blocked[cell] = true
	_solid[cell] = true


## Najniższa kratka ściany góry w kolumnie `x`, nie niżej niż `max_row`; -1, gdy jej tam nie ma.
func hill_foot(x: int, max_row: int) -> int:
	var patterns: WangPatterns = load(HILL_PATTERNS)
	for y in range(max_row, -1, -1):
		if patterns.covers(Vector2i(x, y), _tiers[0]):
			return y
	return -1


## Wodospad od górnego brzegu mapy przez wszystkie piętra do wody poniżej. `column` = lewa z 2 kratek wody.
## Każda ściana musi być pod nim prosta. Leży w Decor (zostaje w walce) i nad przeszkodami, które zasłaniałyby Decor.
func add_waterfall(column: int) -> void:
	var foot := Vector2i(column, 0)
	for y in size.y:
		var kind := _fall_kind(column, y)
		_paint_fall(column, y, kind)
		if kind == Fall.FOOT:
			foot = Vector2i(column, y)
			_add_effect(MIST_SCENE, foot)
		if kind == Fall.SHORE:
			fall_mouth = Vector2i(column, y)
			for scene: String in [MIST_SCENE, SPLASH_SCENE]:
				_add_effect(scene, fall_mouth)
			_add_effect(RAINBOW_SCENE, foot)  # tylko przy najniższym progu
			return
	push_error("Wodospad w kolumnie %d nie dochodzi do wody" % column)


## Efekt (mgiełka, tęcza) u stóp progu; `cell` = lewa z 2 kratek wody.
func _add_effect(scene_path: String, cell: Vector2i) -> void:
	var effect: Node2D = (load(scene_path) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	root.add_child(effect, true)
	effect.owner = root
	effect.position = Vector2(cell.x + 1, cell.y + 1) * Grid.TILE_SIZE


## Żywa woda w stawie; ujście wodospadu ma własną, animowaną wodę.
func add_pond_water(mask_path: String) -> void:
	var skip := {}
	for i in 2:
		skip[fall_mouth + Vector2i.RIGHT * i] = true
	add_living_water(mask_path, skip, Vector2(fall_mouth + Vector2i.ONE) * Grid.TILE_SIZE)


func _fall_kind(column: int, y: int) -> Fall:
	if _is_sea(Vector2i(column, y)) or _is_sea(Vector2i(column + 1, y)):
		return Fall.SHORE
	for cells in _tiers:
		for row in WALL_ROWS + 1:  # próg, środek ściany, stopa
			var left := _is_wall_top(Vector2i(column, y - row), cells)
			if left != _is_wall_top(Vector2i(column + 1, y - row), cells):
				push_error("Krzywa ściana pod wodospadem: kolumna %d, rząd %d" % [column, y - row])
			if left:
				return [Fall.LIP, Fall.MIDDLE, Fall.FOOT][row]
	return Fall.STREAM


func _is_sea(cell: Vector2i) -> bool:
	return _terrain.has("sea") and _patterns("sea").covers(cell, _terrain["sea"])


func _paint_fall(column: int, y: int, kind: Fall) -> void:
	for i in FALL_COLUMNS:
		var c := Vector2i(column - 1 + i, y)
		var is_water := i > 0 and i < FALL_COLUMNS - 1
		decor.set_cell(c, FALL_SOURCE, Vector2i(i, kind))
		if is_water or _solid.has(c):
			obstacles.set_cell(c, FALL_SOURCE, Vector2i(i, kind))
			_solid[c] = true
		_blocked[c] = true
		_falls[c] = true


## Pnącza (1×2 kratki) na prostych kawałkach ścian. Leżą w warstwie przeszkód, bo ta jest nad podłożem,
## a grafika ściany zostaje pod nimi w Ground.
func hang_vines(chance: float) -> void:
	for cells in _tiers:
		for y in size.y - 1:
			for x in size.x:
				var c := Vector2i(x, y)
				if _is_wall_top(c, cells) and not _falls.has(c) and rng.randf() < chance:
					var vine := rng.randi() % VINES
					obstacles.set_cell(c, VINE_SOURCE, Vector2i(vine, 0))
					obstacles.set_cell(c + Vector2i.DOWN, VINE_SOURCE, Vector2i(vine, 1))


## Drzewa, krzaki, kamienie i kwiaty na półkach; stoją tylko tam, gdzie zmieści się cały footprint.
func plant_shelves(chance: float) -> void:
	var free := _shelf_cells()
	for y in size.y:
		for x in size.x:
			var c := Vector2i(x, y)
			if not free.has(c) or rng.randf() >= chance:
				continue
			var plant: Node2D = (load(NATURE_DIR + SHELF_SCENES[rng.randi() % SHELF_SCENES.size()] + ".tscn") as PackedScene) \
					.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
			var cells: Array[Vector2i] = [c]
			if plant is MapObject:
				plant.cell = c
				cells = plant.covered_cells()
			if not cells.all(func(at: Vector2i) -> bool: return free.has(at)):
				plant.free()
				continue
			root.add_child(plant, true)
			plant.owner = root
			plant.position = Grid.to_position(c)
			for at in cells:
				for dy in range(-1, 2):
					for dx in range(-1, 2):
						free.erase(at + Vector2i(dx, dy))


## Kratki całe na trawie półek (bez krawędzi i ścian wyższego piętra).
func _shelf_cells() -> Dictionary:
	var result := {}
	for tier in _tiers.size():
		var higher := TerrainShape.with_wall(_tiers[tier + 1], WALL_ROWS) if tier + 1 < _tiers.size() else {}
		for y in size.y:
			for x in size.x:
				var c := Vector2i(x, y)
				if not _falls.has(c) and _all_corners(c, _tiers[tier]) and not _any_corner(c, higher):
					result[c] = true
	return result


func _is_wall_top(cell: Vector2i, cells: Dictionary) -> bool:
	return cells.has(cell) and cells.has(cell + Vector2i.RIGHT) \
			and not cells.has(cell + Vector2i.DOWN) and not cells.has(cell + Vector2i.ONE)


static func _all_corners(cell: Vector2i, cells: Dictionary) -> bool:
	return [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ONE].all(func(d: Vector2i) -> bool: return cells.has(cell + d))


static func _any_corner(cell: Vector2i, cells: Dictionary) -> bool:
	return [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ONE].any(func(d: Vector2i) -> bool: return cells.has(cell + d))
