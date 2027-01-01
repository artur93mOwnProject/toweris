extends TestCase
## Mapa świata: gracz widzi obraz terenu, a kafelki pod nim trzymają kolizje. Obraz musi pokrywać całą mapę.

const WORLD := "res://scenes/world/world.tscn"
const HOME_CELLS := 1508  ## tyle kratek krainy 1 jest dostępnych od Erabary


func test_painting_covers_the_whole_map() -> void:
	var map: Node = (load(WORLD) as PackedScene).instantiate()
	var ground: TileMapLayer = map.get_node("Ground")
	var painting: Sprite2D = map.get_node("Painting")
	assert_eq(Vector2i(painting.texture.get_size()), ground.get_used_rect().size * Grid.TILE_SIZE)
	assert_eq(painting.offset, Vector2.ZERO)
	assert_false(painting.centered)
	map.free()


## Brzeg na obrazie nie trzyma się siatki, ale nie może kłamać: chodzi się po lądzie, a morze blokuje.
func test_shore_tells_the_truth_about_the_way() -> void:
	var map := (load(WORLD) as PackedScene).instantiate()
	var collision := MapCollision.new(map)
	var ground: TileMapLayer = map.get_node("Ground")
	var water := Image.load_from_file(ProjectSettings.globalize_path(WorldPainting.WATER_PICTURE))
	var wet := func(c: Vector2i) -> float:
		var count := 0
		for i in Grid.TILE_SIZE * Grid.TILE_SIZE / 4:
			count += int(water.get_pixelv(c * Grid.TILE_SIZE + Vector2i(i % 8, i / 8) * 2).r > 0.5)
		return count / 64.0
	var reach := MapReach.reachable(collision.hero_cell, collision.bounds, collision.is_walkable)
	for c: Vector2i in reach:
		if ground.get_cell_source_id(c) != WorldChart.Terrain.SEA:  # most to droga nad wodą
			assert_true(wet.call(c) < 0.35, "woda na wolnej kratce %s" % c)
	map.free()


## Kratki krainy 1, z której są zapisy gry: mapa ma je zostawić tak, jak były.
func test_home_region_keeps_its_ways() -> void:
	var map := (load(WORLD) as PackedScene).instantiate()
	var collision := MapCollision.new(map)
	var reach := MapReach.reachable(collision.hero_cell, collision.bounds, collision.is_walkable)
	assert_eq(reach.size(), HOME_CELLS)
	assert_true(collision.leaks().is_empty() and collision.unreachable_exits().is_empty())
	map.free()
