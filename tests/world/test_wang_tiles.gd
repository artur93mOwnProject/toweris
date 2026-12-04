extends TestCase
## Testy kafelków przejść Wang (trawa ↔ ścieżka).

const GRASS_PATH := preload("res://data/tiles/grass_path_wang.tres")


func test_mask_reads_four_corner_vertices() -> void:
	var lower := {Vector2i(1, 0): true, Vector2i(1, 1): true}
	assert_eq(WangTiles.mask_at(Vector2i(0, 0), lower), WangTiles.NE | WangTiles.SE, "ścieżka po prawej")
	assert_eq(WangTiles.mask_at(Vector2i(1, 0), lower), WangTiles.NW | WangTiles.SW, "ścieżka po lewej")
	assert_eq(WangTiles.mask_at(Vector2i(5, 5), lower), 0, "sama trawa")


func test_grass_path_set_covers_every_corner_combination() -> void:
	assert_true(GRASS_PATH.is_complete(), "16 kafelków, każdy kształt ścieżki da się narysować")


func test_plain_grass_and_plain_path_tiles() -> void:
	var lower := {}
	for y in 3:
		for x in 3:
			lower[Vector2i(x, y)] = true
	assert_eq(GRASS_PATH.tile_for(Vector2i(0, 0), lower), Vector2i(2, 1), "środek ścieżki")
	assert_eq(GRASS_PATH.tile_for(Vector2i(8, 8), lower), Vector2i(0, 3), "trawa")


func test_incomplete_set_is_reported() -> void:
	var tiles := WangTiles.new()
	tiles.tiles = {0: Vector2i.ZERO}
	assert_false(tiles.is_complete())
