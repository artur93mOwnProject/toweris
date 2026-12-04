extends TestCase
## Testy dobierania kafelków ścieżki.

var cells := {}


func before_each() -> void:
	cells = {}


func test_inside_of_wide_area_is_center() -> void:
	_rect(0, 0, 3, 3)
	assert_eq(TerrainAutotile.tile_for(Vector2i(1, 1), cells), Vector2i(1, 8))


func test_corners_and_edges_of_rectangle() -> void:
	_rect(0, 0, 3, 3)
	assert_eq(TerrainAutotile.tile_for(Vector2i(0, 0), cells), Vector2i(0, 7), "lewy górny róg")
	assert_eq(TerrainAutotile.tile_for(Vector2i(1, 0), cells), Vector2i(1, 7), "góra")
	assert_eq(TerrainAutotile.tile_for(Vector2i(2, 0), cells), Vector2i(2, 7), "prawy górny róg")
	assert_eq(TerrainAutotile.tile_for(Vector2i(0, 1), cells), Vector2i(0, 8), "lewo")
	assert_eq(TerrainAutotile.tile_for(Vector2i(2, 1), cells), Vector2i(2, 8), "prawo")
	assert_eq(TerrainAutotile.tile_for(Vector2i(0, 2), cells), Vector2i(0, 9), "lewy dolny róg")
	assert_eq(TerrainAutotile.tile_for(Vector2i(1, 2), cells), Vector2i(1, 9), "dół")
	assert_eq(TerrainAutotile.tile_for(Vector2i(2, 2), cells), Vector2i(2, 9), "prawy dolny róg")


func test_inner_corner_where_paths_meet() -> void:
	# Pionowa ścieżka x=0..1 i pozioma odnoga w prawo y=3..4: przy złączeniu trawa jest tylko po skosie.
	_rect(0, 0, 2, 8)
	_rect(2, 3, 4, 2)
	assert_eq(TerrainAutotile.tile_for(Vector2i(1, 3), cells), Vector2i(5, 9), "trawa po skosie w prawo-górę")
	assert_eq(TerrainAutotile.tile_for(Vector2i(1, 4), cells), Vector2i(5, 8), "trawa po skosie w prawo-dół")


func test_inner_corners_on_left_side() -> void:
	_rect(4, 0, 2, 8)
	_rect(0, 3, 4, 2)
	assert_eq(TerrainAutotile.tile_for(Vector2i(4, 3), cells), Vector2i(6, 9), "trawa po skosie w lewo-górę")
	assert_eq(TerrainAutotile.tile_for(Vector2i(4, 4), cells), Vector2i(6, 8), "trawa po skosie w lewo-dół")


func test_one_cell_wide_path_falls_back_to_center() -> void:
	_rect(0, 0, 1, 3)
	assert_eq(TerrainAutotile.tile_for(Vector2i(0, 1), cells), Vector2i(1, 8))


func _rect(x: int, y: int, w: int, h: int) -> void:
	for dy in h:
		for dx in w:
			cells[Vector2i(x + dx, y + dy)] = true


func test_smooth_widens_one_cell_line() -> void:
	_rect(0, 0, 6, 1)
	TerrainAutotile.smooth(cells, Rect2i(-10, -10, 30, 30))
	_assert_all_drawable()


func test_smooth_fixes_diagonal_staircase() -> void:
	for i in 6:  # schodki 2×2 przesuwane po skosie
		_rect(i, i, 2, 2)
	TerrainAutotile.smooth(cells, Rect2i(-10, -10, 30, 30))
	_assert_all_drawable()


func test_smooth_does_not_change_drawable_shape() -> void:
	_rect(0, 0, 3, 3)
	TerrainAutotile.smooth(cells, Rect2i(-10, -10, 30, 30))
	assert_eq(cells.size(), 9)


func test_smooth_stays_inside_bounds() -> void:
	_rect(0, 0, 6, 1)
	TerrainAutotile.smooth(cells, Rect2i(0, 0, 6, 1))
	for c: Vector2i in cells:
		assert_true(Rect2i(0, 0, 6, 1).has_point(c), "komórka %s poza mapą" % c)


func _assert_all_drawable() -> void:
	for c: Vector2i in cells:
		assert_true(TerrainAutotile.fixes_for(c, cells).is_empty(), "komórki %s nie da się narysować" % c)
