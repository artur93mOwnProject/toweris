extends TestCase
## Testy oddechu potwora (skala sprite'a w fazie oddechu).


func test_breath_starts_and_ends_at_normal_shape() -> void:
	assert_eq(Breathing.scale_at(0.0, 0.04), Vector2.ONE)
	var end := Breathing.scale_at(1.0, 0.04)
	assert_almost(end.x, 1.0)
	assert_almost(end.y, 1.0)


func test_middle_of_breath_is_widest_and_flattest() -> void:
	var mid := Breathing.scale_at(0.5, 0.04)
	assert_almost(mid.x, 1.04)
	assert_almost(mid.y, 0.96)


func test_no_breathing_without_amount() -> void:
	var node := Node2D.new()
	assert_eq(Breathing.start(node, 0.0), null)
	assert_eq(node.scale, Vector2.ONE)
	node.free()
