extends TestCase
## Testy kursora kwiatu umiejętności: najpierw umiejętności w płatku, potem obrót na sąsiedni płatek.


func test_right_walks_skills_then_turns() -> void:
	var cursor := SkillTreeCursor.new()
	assert_eq(cursor.move_side(1), 0, "lewa → prawa w tym samym płatku")
	assert_eq(cursor.side, 1)
	assert_eq(cursor.move_side(1), 1, "za prawą: obrót na następny płatek")
	assert_eq(cursor.petal, 1)
	assert_eq(cursor.side, 0, "w nowym płatku od lewej")


func test_left_wraps_to_last_petal_from_its_right_side() -> void:
	var cursor := SkillTreeCursor.new()
	assert_eq(cursor.move_side(-1), -1)
	assert_eq(cursor.petal, SkillTreeCursor.PETALS - 1)
	assert_eq(cursor.side, 1)


func test_rings_stay_in_bounds() -> void:
	var cursor := SkillTreeCursor.new()
	cursor.move_ring(-1)
	assert_eq(cursor.stage, 0)
	for i in 6:
		cursor.move_ring(1)
	assert_eq(cursor.stage, SkillTreeCursor.RINGS - 1)


func test_last_ring_has_one_place_on_the_axis() -> void:
	var cursor := SkillTreeCursor.new()
	cursor.move_side(1)
	for i in 3:
		cursor.move_ring(1)
	assert_eq(cursor.side, 0, "z prawej strony na jedyne miejsce")
	assert_eq(cursor.move_side(1), 1, "od razu następny płatek")
	assert_eq(cursor.move_side(-1), -1)
	assert_eq(cursor.side, 0)
