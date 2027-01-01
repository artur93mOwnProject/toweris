extends TestCase
## Malowane skały i korzenie: każda mapa z górami ma obraz terenu tuż nad kafelkami, wielkości mapy.

const MAPS: Array[String] = ["village", "pond", "rocks", "ruins", "blossom", "home", "forest_1", "kohaku", "hollow", "hollow_2", "hollow_3", "passage", "camp", "road", "wakaba", "arena", "labyrinth_1", "labyrinth_2", "labyrinth_3"]
const HANGINGS := [11, 12]  ## pnącza i wodospad (HillMapBuilder.VINE_SOURCE, FALL_SOURCE)


func test_terrain_painting_covers_the_tiles() -> void:
	for map_name in MAPS:
		var map := (load("res://scenes/world/%s.tscn" % map_name) as PackedScene).instantiate()
		var painting := map.get_node_or_null("PlacePainting") as Sprite2D
		assert_true(painting != null, "%s: malowany teren" % map_name)
		if painting:
			var ground := map.get_node("Ground") as TileMapLayer
			var obstacles := map.get_node("Obstacles")
			assert_eq(painting.get_index(), obstacles.get_index() + 1, "%s: tuż nad kafelkami" % map_name)
			assert_true(Vector2(ground.get_used_rect().size * Grid.TILE_SIZE) >= painting.texture.get_size(), "%s: nie większy niż mapa" % map_name)
		map.free()


func test_vines_and_waterfall_hang_over_the_painting() -> void:
	var map := (load("res://scenes/world/pond.tscn") as PackedScene).instantiate()
	var hangings := map.get_node_or_null("Hangings") as TileMapLayer
	assert_true(hangings != null and hangings.get_index() > map.get_node("PlacePainting").get_index(), "nad malowaną skałą")
	if hangings:
		for cell in hangings.get_used_cells():
			assert_true(hangings.get_cell_source_id(cell) in HANGINGS, "tylko pnącza i wodospad: %s" % cell)
	map.free()


func test_map_tab_shows_the_painting() -> void:
	var map := (load("res://scenes/world/kohaku.tscn") as PackedScene).instantiate()
	var snapshot := MapSnapshot.new(map, map.get_node("Ground") as TileMapLayer)
	snapshot._ready()
	var terrain := snapshot.get_child(0).get_children().map(func(n: Node) -> String: return n.name)
	assert_true("PlacePainting" in terrain and "Ground" in terrain, "teren w zakładce mapy: %s" % [terrain])
	snapshot.free()
	map.free()
