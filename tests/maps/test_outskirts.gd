extends TestCase
## Plenery wokół wioski: staw i skałki. Kratki przybycia zgadzają się z mapami, z których się przychodzi,
## na pomost da się wejść, a slime'y i skały do wspinaczki stoją tam, gdzie bohater dojdzie.

const HOME := "res://scenes/world/home.tscn"
const VILLAGE := "res://scenes/world/village.tscn"
const POND := "res://scenes/world/pond.tscn"
const ROCKS := "res://scenes/world/rocks.tscn"
const PIER_LENGTH := 4
const SLIMES := 3


func test_arrivals_match_neighbour_maps() -> void:
	for pair: Array in [[VILLAGE, POND], [HOME, ROCKS]]:
		var from := (load(pair[0]) as PackedScene).instantiate()
		var to := (load(pair[1]) as PackedScene).instantiate()
		for child in from.get_children():
			if child is MapExit and child.target_map == pair[1]:
				assert_eq(child.spawn_cell, MapCollision.new(to).hero_cell, (pair[1] as String).get_file())
		from.free()
		to.free()


func test_pier_leads_over_water() -> void:
	var map := (load(POND) as PackedScene).instantiate()
	var collision := MapCollision.new(map)
	var reach := _reach(collision)
	var end := Grid.to_cell((map.get_node("Pier") as Node2D).position) + Vector2i.DOWN * (PIER_LENGTH - 1)
	assert_true(reach.has(end), "koniec pomostu %s osiągalny" % end)
	for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]:
		assert_false(collision.is_walkable(end + side), "wokół końca pomostu jest woda")
	map.free()


func test_waterfall_reaches_the_pond_and_blocks_the_way() -> void:
	var map := (load(POND) as PackedScene).instantiate()
	var decor: TileMapLayer = map.get_node("Decor")
	var collision := MapCollision.new(map)
	var kinds := {}
	for cell in decor.get_used_cells_by_id(HillMapBuilder.FALL_SOURCE):
		var tile := decor.get_cell_atlas_coords(cell)
		kinds[tile.y] = true
		if tile.x == 1 or tile.x == 2:
			assert_false(collision.is_walkable(cell), "woda na %s blokuje" % cell)
	for kind: int in HillMapBuilder.Fall.values():
		assert_true(kinds.has(kind), "wodospad ma kawałek %s" % HillMapBuilder.Fall.find_key(kind))
	map.free()


func test_rocks_have_reachable_slimes_and_climbing_rocks() -> void:
	var map := (load(ROCKS) as PackedScene).instantiate()
	var reach := _reach(MapCollision.new(map))
	var slimes := 0
	var climbing := 0
	for child in map.get_children():
		if child is Monster:
			slimes += 1
			assert_true(reach.has(Grid.to_cell(child.position)), "%s osiągalny" % child.name)
		elif child.name.begins_with("ClimbingRock"):
			climbing += 1
			assert_true(reach.has(Grid.to_cell(child.position) + Vector2i.DOWN), "%s: dojście od południa" % child.name)
	assert_eq(slimes, SLIMES)
	assert_true(climbing > 0, "jest skała do wspinaczki")
	map.free()


func _reach(collision: MapCollision) -> Dictionary:
	return MapReach.reachable(collision.hero_cell, collision.bounds, collision.is_walkable)


func test_bay_is_wider_than_the_waterfall() -> void:
	var map := (load(POND) as PackedScene).instantiate()
	var decor: TileMapLayer = map.get_node("Decor")
	var mask: Image = (map.get_node("LivingWater") as LivingWater).texture.get_image()
	var mouth := Vector2i.ZERO  # lewa kratka wody w ujściu
	for cell in decor.get_used_cells_by_id(HillMapBuilder.FALL_SOURCE, Vector2i(1, HillMapBuilder.Fall.SHORE)):
		mouth = cell
	var row := (mouth.y + 1) * Grid.TILE_SIZE + Grid.TILE_SIZE / 2
	for x: int in [mouth.x - 1, mouth.x + 2]:
		assert_true(mask.get_pixel(x * Grid.TILE_SIZE + Grid.TILE_SIZE / 2, row).r > 0.5, "woda obok wodospadu w kolumnie %d" % x)
	map.free()
