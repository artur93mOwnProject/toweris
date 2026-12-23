extends TestCase
## Kształty terenu mapy świata i dobór kafelków po otoczeniu 4×4 (WangPatterns).

const BOUNDS := Rect2i(0, 0, 30, 24)


func test_every_smoothed_blob_has_all_tiles() -> void:
	var noise := FastNoiseLite.new()
	noise.frequency = 0.1
	for terrain: String in WorldMapBuilder.TERRAINS:
		var patterns: WangPatterns = load(WorldMapBuilder.PATTERNS % terrain)
		for seed_value in 5:
			noise.seed = seed_value
			var cells := TerrainShape.blob(Vector2(15, 12), Vector2(8, 6), noise, 0.4, BOUNDS)
			TerrainShape.smooth(cells, BOUNDS)
			var missing := 0
			for y in BOUNDS.size.y:
				for x in BOUNDS.size.x:
					if patterns.tile_for(Vector2i(x, y), cells) == WangPatterns.NONE:
						missing += 1
			assert_eq(missing, 0, "%s, ziarno %d" % [terrain, seed_value])


func test_tall_terrain_has_wall_below() -> void:
	var patterns := WangPatterns.new()
	patterns.tall = true
	var high := {Vector2i(3, 3): true}
	assert_eq(patterns.terrain_at(Vector2i(3, 3), high), WangPatterns.HIGH)
	assert_eq(patterns.terrain_at(Vector2i(3, 4), high), WangPatterns.WALL)
	assert_eq(patterns.terrain_at(Vector2i(3, 5), high), WangPatterns.LOW)


func test_low_terrain_is_described_the_other_way() -> void:
	var patterns := WangPatterns.new()
	patterns.describes_low = true
	assert_eq(patterns.terrain_at(Vector2i.ZERO, {Vector2i.ZERO: true}), WangPatterns.LOW)
	assert_true(patterns.covers(Vector2i.ZERO, {Vector2i.ZERO: true}))
	assert_false(patterns.covers(Vector2i(4, 4), {Vector2i.ZERO: true}))


func test_keep_away_leaves_a_grass_strip() -> void:
	var cells := {Vector2i(0, 0): true, Vector2i(1, 0): true, Vector2i(2, 0): true}
	TerrainShape.keep_away(cells, {Vector2i(3, 0): true})
	assert_eq(cells.keys(), [Vector2i(0, 0), Vector2i(1, 0)])


func test_specks_vanish_and_big_pieces_stay() -> void:
	var cells := {Vector2i(0, 0): true, Vector2i(5, 5): true, Vector2i(6, 5): true, Vector2i(7, 5): true}
	TerrainShape.drop_specks(cells, 3)
	assert_eq(cells.size(), 3)


func test_tapered_path_gets_thinner() -> void:
	var cells := PathShape.cells_tapered([Vector2i(0, 10), Vector2i(20, 10)] as Array[Vector2i], 9.0, 3.0)
	var height := func(x: int) -> int:
		return cells.keys().filter(func(c: Vector2i) -> bool: return c.x == x).size()
	assert_true(height.call(1) > height.call(19))


func test_clouds_drift_by_whole_pixels() -> void:
	for i in 20:
		var offset := CloudDrift.offset_at(i * 0.77)
		assert_eq(offset, roundf(offset))
