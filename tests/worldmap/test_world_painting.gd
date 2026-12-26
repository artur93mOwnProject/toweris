extends TestCase
## Mapa świata: gracz widzi obraz terenu, a kafelki pod nim trzymają kolizje. Obraz musi pokrywać całą mapę.

const WORLD := "res://scenes/world/world.tscn"


func test_painting_covers_the_whole_map() -> void:
	var map: Node = (load(WORLD) as PackedScene).instantiate()
	var ground: TileMapLayer = map.get_node("Ground")
	var painting: Sprite2D = map.get_node("Painting")
	assert_eq(Vector2i(painting.texture.get_size()), ground.get_used_rect().size * Grid.TILE_SIZE)
	assert_eq(painting.offset, Vector2.ZERO)
	assert_false(painting.centered)
	map.free()
