extends TestCase
## Testy rozstawienia płatków: równy odstęp od brzegu środka kwiatu bez względu na kształt płatka.


## Prostokąt `w`×`h` nieprzezroczystych pikseli na środku przezroczystego obrazu `size`×`size`.
func _shape(size: int, w: int, h: int, shift := Vector2i.ZERO) -> PackedVector2Array:
	var image := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var start := Vector2i((size - w) / 2, (size - h) / 2) + shift
	image.fill_rect(Rect2i(start, Vector2i(w, h)), Color.WHITE)
	return FlowerLayout.opaque_offsets(image)


func test_reach_measures_shape_edge() -> void:
	var square := _shape(10, 4, 4)
	assert_almost(FlowerLayout.reach(square, Vector2.UP), 2.0)
	assert_almost(FlowerLayout.reach(square, Vector2.RIGHT), 2.0)
	assert_almost(FlowerLayout.reach(PackedVector2Array(), Vector2.UP), 0.0, 0.0001, "pusty kształt")


func test_gap_is_equal_for_narrow_and_wide_petals() -> void:
	var center := _shape(10, 10, 10)
	for petal in [_shape(20, 6, 16), _shape(20, 16, 6)]:
		var offset := FlowerLayout.petal_offset(petal, center, Vector2.UP, 2.0)
		var inner_edge := -offset.y - FlowerLayout.reach(petal, Vector2.DOWN)
		assert_almost(inner_edge, 7.0, 0.0001, "brzeg środka 5 + odstęp 2")


func test_off_center_art_is_pulled_back() -> void:
	var center := _shape(10, 10, 10)
	var shifted := _shape(20, 6, 6, Vector2i(0, 3))  # grafika przesunięta w dół tekstury
	var plain := _shape(20, 6, 6)
	var a := FlowerLayout.petal_offset(shifted, center, Vector2.UP, 2.0)
	var b := FlowerLayout.petal_offset(plain, center, Vector2.UP, 2.0)
	assert_almost(a.y - b.y, -3.0, 0.0001, "tekstura wyżej o tyle, o ile grafika jest niżej")
