extends TestCase
## Testy kołysania strzałki: całe piksele, w stronę strzałki, w granicach DISTANCE.


func test_starts_and_returns_to_rest() -> void:
	assert_eq(ArrowBob.offset(0.0, Vector2i.UP), Vector2i.ZERO)
	assert_eq(ArrowBob.offset(ArrowBob.PERIOD, Vector2i.UP), Vector2i.ZERO)


func test_moves_toward_arrow_direction() -> void:
	assert_eq(ArrowBob.offset(ArrowBob.PERIOD / 2.0, Vector2i.RIGHT), Vector2i(ArrowBob.DISTANCE, 0))
	assert_eq(ArrowBob.offset(ArrowBob.PERIOD / 2.0, Vector2i.UP), Vector2i(0, -ArrowBob.DISTANCE))


func test_never_leaves_range() -> void:
	for i in 50:
		var o := ArrowBob.offset(i * 0.05, Vector2i.DOWN)
		assert_true(o.y >= 0 and o.y <= ArrowBob.DISTANCE and o.x == 0, "t=%.2f" % (i * 0.05))
