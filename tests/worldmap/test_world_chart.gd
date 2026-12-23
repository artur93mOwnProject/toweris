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


func test_clouds_cover_only_unknown_regions() -> void:
	var chart := _chart()
	chart.discover(Vector2i(2, 10))
	var cover := chart.cloud_cover(LANDMARK)
	assert_eq(cover.get_pixel(5, 5).a, 0.0, "odkryte")
	assert_eq(cover.get_pixel(ROOT_COLUMN, 5).a, 0.0, "widać brzeg krainy")
	assert_eq(cover.get_pixel(35, 5).a, 1.0, "nieodkryte")


func test_landmark_is_always_visible() -> void:
	assert_eq(_chart().cloud_cover(Vector2i(35, 13)).get_pixel(35, 5).a, 0.0)


func test_mini_image_shows_root_and_clouds() -> void:
	var chart := _chart()
	chart.discover(Vector2i(2, 10))
	var mini := chart.mini_image(chart.cloud_cover(LANDMARK))
	assert_eq(mini.get_size(), SIZE / WorldChart.MINI_STEP)
	assert_eq(mini.get_pixelv(WorldChart.mini_point(Vector2i(ROOT_COLUMN, 4))), WorldChart.COLORS[T.ROOT])
	assert_eq(mini.get_pixel(1, 1), WorldChart.COLORS[T.GRASS])


func test_terrain_numbers_match_the_tileset() -> void:
	for i in WorldMapBuilder.TERRAINS.size():
		assert_eq(T.keys()[i + 1], WorldMapBuilder.TERRAINS[i].to_upper(), "źródło %d" % (i + 1))


func test_start_region_is_closed_and_leads_to_the_passage() -> void:
	var map := (load(WORLD) as PackedScene).instantiate()
	var collision := MapCollision.new(map)
	var reach := MapReach.reachable(collision.hero_cell, collision.bounds, collision.is_walkable)
	var passage: Node2D = map.get_node("ExitPassage")
	assert_true(reach.has(Grid.to_cell(passage.position)), "da się dojść do przejścia pod korzeniem")
	var hanataka := Grid.to_cell((map.get_node("Hanataka") as Node2D).position)
	for c: Vector2i in reach:
		if c.y < hanataka.y or (c.x > hanataka.x + 32):
			assert_true(false, "bohater wyszedł poza krainę 1: %s" % c)
			break
	var chart := WorldChart.from_layers(map.get_node("Ground"), map.get_node("Obstacles"))
	chart.discover(collision.hero_cell)
	assert_true(chart.is_discovered(Grid.to_cell(passage.position) + Vector2i.DOWN), "most łączy oba brzegi rzeki")
	assert_false(chart.is_discovered(hanataka + Vector2i(46, 20)), "kraina stolicy pod chmurami")
	map.free()


## Trawa z pionowym korzeniem w kolumnie ROOT_COLUMN.
func _chart() -> WorldChart:
	var terrain := {}
	for y in SIZE.y:
		for x in SIZE.x:
			terrain[Vector2i(x, y)] = T.ROOT if x == ROOT_COLUMN else T.GRASS
	return WorldChart.new(terrain, SIZE)
