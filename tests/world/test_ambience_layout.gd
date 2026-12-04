extends TestCase
## Testy rozmiarów efektów klimatu pleneru.


func test_map_rect_covers_used_cells_in_pixels() -> void:
	assert_eq(AmbienceLayout.map_rect_px(Rect2i(0, 0, 36, 24)), Rect2(0, 0, 576, 384))
	assert_eq(AmbienceLayout.map_rect_px(Rect2i(2, 1, 3, 3)), Rect2(32, 16, 48, 48))


func test_pollen_density_grows_with_map_size() -> void:
	var home := AmbienceLayout.pollen_amount(Rect2(0, 0, 576, 384))
	var forest := AmbienceLayout.pollen_amount(Rect2(0, 0, 640, 416))
	assert_true(forest > home, "większa mapa, więcej pyłków")
	assert_eq(home, 44)


func test_pollen_amount_is_clamped() -> void:
	assert_eq(AmbienceLayout.pollen_amount(Rect2(0, 0, 16, 16)), AmbienceLayout.MIN_POLLEN)
	assert_eq(AmbienceLayout.pollen_amount(Rect2(0, 0, 10000, 10000)), AmbienceLayout.MAX_POLLEN)
