extends TestCase
## Maska żywej wody: co jest wodą, odległość od brzegu i od brzegu powyżej; mapy z wodą mają LivingWater.

const SIZE := Vector2i(20, 16)
const LAND_ROWS := 3
const PAINTED: Array[String] = ["Painting", "PlacePainting", "Hangings"]
const WATER_MAPS: Array[String] = ["res://scenes/world/world.tscn", "res://scenes/world/mine_yard.tscn", "res://scenes/world/pond.tscn", "res://scenes/world/village.tscn",
		"res://scenes/world/kohaku.tscn"]


func test_distance_grows_away_from_the_bank() -> void:
	var image := WaterMask.bake(_water_below_land(), SIZE)
	assert_eq(image.get_pixel(10, 0).r8, 0, "ląd")
	assert_eq(image.get_pixel(10, LAND_ROWS).r8, 255, "woda")
	for step: int in [1, 5, 9]:
		var pixel := image.get_pixel(10, LAND_ROWS - 1 + step)
		assert_eq(pixel.g8, step * WaterMask.SCALE, "%d px od brzegu" % step)
		assert_eq(pixel.b8, step * WaterMask.SCALE, "%d px pod brzegiem" % step)


func test_map_edge_is_not_a_bank() -> void:
	var water := PackedByteArray()
	water.resize(SIZE.x * SIZE.y)
	water.fill(1)
	assert_eq(WaterMask.bake(water, SIZE).get_pixel(0, 0).g8, WaterMask.MAX_DISTANCE * WaterMask.SCALE)


func test_water_highlights_are_water_and_foam_is_not() -> void:
	for water: Color in [Color8(3, 123, 234), Color8(130, 201, 228), Color8(196, 239, 243)]:
		assert_true(WaterMask.is_water(water), "%s to woda" % water)
	for land: Color in [Color8(249, 249, 248), Color8(114, 174, 50), Color8(246, 176, 26), Color8(117, 64, 32)]:
		assert_false(WaterMask.is_water(land), "%s to brzeg" % land)


func test_water_maps_have_living_water_under_objects() -> void:
	for path in WATER_MAPS:
		var map := (load(path) as PackedScene).instantiate()
		var water := map.get_node_or_null("LivingWater") as LivingWater
		assert_true(water != null and water.texture != null, "%s: żywa woda" % path.get_file())
		var obstacles := map.get_node("Obstacles").get_index()
		assert_true(water.get_index() > obstacles, "%s: nad kafelkami" % path.get_file())
		for i in range(obstacles + 1, water.get_index()):  # między nimi może leżeć tylko malowany teren
			assert_true(PAINTED.has(String(map.get_child(i).name)), "%s: %s pod wodą" % [path.get_file(), map.get_child(i).name])
		map.free()


func _water_below_land() -> PackedByteArray:
	var water := PackedByteArray()
	water.resize(SIZE.x * SIZE.y)
	for i in water.size():
		water[i] = 1 if i / SIZE.x >= LAND_ROWS else 0
	return water
