extends TestCase
## Testy ruchów trafienia: liczba obrażeń podskakuje i wraca na miejsce, wstrząs wygasa, wszystko w całych pikselach.


func test_number_rises_then_lands() -> void:
	assert_eq(HitMotion.number_height(0.0), 0)
	assert_eq(HitMotion.number_height(HitMotion.NUMBER_TIME * 0.3), HitMotion.NUMBER_RISE, "szczyt wyskoku")
	assert_eq(HitMotion.number_height(HitMotion.NUMBER_TIME * 0.6), 0, "opada")
	assert_eq(HitMotion.number_height(HitMotion.NUMBER_TIME * 0.8), HitMotion.NUMBER_BOUNCE, "mały podskok")
	assert_eq(HitMotion.number_height(HitMotion.NUMBER_TIME * 2.0), 0, "potem stoi")


func test_number_never_goes_below_start() -> void:
	for i in 51:
		var h := HitMotion.number_height(HitMotion.NUMBER_TIME * i / 50.0)
		assert_true(h >= 0 and h <= HitMotion.NUMBER_RISE, "t=%d/50: %d" % [i, h])


func test_shake_fades_out_and_ends_still() -> void:
	var offsets := HitMotion.shake_offsets(2)
	assert_eq(offsets, [Vector2i(2, 0), Vector2i(-2, 0), Vector2i(1, 0), Vector2i(-1, 0), Vector2i.ZERO] as Array[Vector2i])
	assert_eq(HitMotion.shake_offsets(0), [Vector2i.ZERO] as Array[Vector2i], "bez wstrząsu ekran stoi")


func test_knockback_goes_with_the_blow() -> void:
	assert_eq(HitMotion.knockback(Vector2(-48, 0), false), Vector2i(-2, 0))
	assert_eq(HitMotion.knockback(Vector2(30, 0), true), Vector2i(4, 0))
	assert_eq(HitMotion.knockback(Vector2(0, -16), false), Vector2i(0, -2), "walka w pionie odrzuca w górę")
