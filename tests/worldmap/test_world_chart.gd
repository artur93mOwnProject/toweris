extends TestCase
## Minimapa świata: krainy dzielą morze i korzenie, nieodkryte leżą pod chmurami, a mapa świata jest
## zbudowana tak, że z krainy startowej nie da się obejść korzeni.

const WORLD := "res://scenes/world/world.tscn"
const SIZE := Vector2i(40, 20)
const ROOT_COLUMN := 20
const LANDMARK := Vector2i(200, 200)  ## poza małą mapą testową

const T := WorldChart.Terrain


func test_root_separates_regions() -> void:
	var chart := _chart()
	chart.discover(Vector2i(2, 10))
	assert_true(chart.is_discovered(Vector2i(18, 3)))
	assert_false(chart.is_discovered(Vector2i(30, 10)), "za korzeniem")
	chart.discover(Vector2i(30, 10))
	assert_true(chart.is_discovered(Vector2i(38, 19)))


func test_mask_opens_only_known_regions() -> void:
	var chart := _chart()
	chart.discover(Vector2i(2, 10))
	var open := chart.reveal_mask(LANDMARK)
	assert_eq(open.get_pixel(5, 5).r, 1.0, "odkryte")
	assert_eq(open.get_pixel(ROOT_COLUMN, 5).r, 1.0, "widać brzeg krainy")
	assert_eq(open.get_pixel(35, 5).r, 0.0, "nieodkryte")


func test_landmark_is_always_visible() -> void:
	assert_eq(_chart().reveal_mask(Vector2i(35, 13)).get_pixel(35, 5).r, 1.0)


func test_mini_picture_matches_the_grid() -> void:
	var map := (load(WORLD) as PackedScene).instantiate()
	var cells := (map.get_node("Ground") as TileMapLayer).get_used_rect().size
	assert_eq(Vector2i(WorldHud.PICTURE.get_size()), WorldChart.mini_point(cells))
	assert_eq(WorldClouds.MINI_BANK.get_size(), WorldHud.PICTURE.get_size())
	map.free()


func test_terrain_numbers_match_the_tileset() -> void:
	for i in WorldMapBuilder.TERRAINS.size():
		assert_eq(T.keys()[i + 1], WorldMapBuilder.TERRAINS[i].to_upper(), "źródło %d" % (i + 1))


func test_start_region_is_closed_and_leads_to_kohaku() -> void:
	var map := (load(WORLD) as PackedScene).instantiate()
	var collision := MapCollision.new(map)
	var reach := MapReach.reachable(collision.hero_cell, collision.bounds, collision.is_walkable)
	var kohaku: Node2D = map.get_node("ExitKohaku")
	assert_true(reach.has(Grid.to_cell(kohaku.position)), "da się dojść do Kohaku")
	var hanataka := Grid.to_cell((map.get_node("Hanataka") as Node2D).position)
	for c: Vector2i in reach:
		if c.y < hanataka.y or (c.x > hanataka.x + 32):
			assert_true(false, "bohater wyszedł poza krainę 1: %s" % c)
			break
	var chart := WorldChart.from_layers(map.get_node("Ground"), map.get_node("Obstacles"))
	chart.discover(collision.hero_cell)
	assert_true(chart.is_discovered(Grid.to_cell(kohaku.position) + Vector2i.DOWN), "most łączy oba brzegi rzeki")
	assert_false(chart.is_discovered(hanataka + Vector2i(46, 20)), "kraina stolicy pod chmurami")
	map.free()


## Trawa z pionowym korzeniem w kolumnie ROOT_COLUMN.
func _chart() -> WorldChart:
	var terrain := {}
	for y in SIZE.y:
		for x in SIZE.x:
			terrain[Vector2i(x, y)] = T.ROOT if x == ROOT_COLUMN else T.GRASS
	return WorldChart.new(terrain, SIZE)
