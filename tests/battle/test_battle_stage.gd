extends TestCase
## Testy rozstawienia walki na mapie: odskok od siebie, gdy jest miejsce; duży potwór stoi.

func _free(_c: Vector2i) -> bool:
	return true


func test_both_step_back_from_each_other() -> void:
	var spots := BattleStage.spots(Vector2i(5, 5), Vector2i(6, 5), Vector2i.ONE, _free)
	assert_eq(spots, [Vector2i(4, 5), Vector2i(7, 5)] as Array[Vector2i])


func test_vertical_encounter_steps_back_vertically() -> void:
	var spots := BattleStage.spots(Vector2i(5, 5), Vector2i(5, 4), Vector2i.ONE, _free)
	assert_eq(spots, [Vector2i(5, 6), Vector2i(5, 3)] as Array[Vector2i])


func test_blocked_cells_keep_their_places() -> void:
	var walls := [Vector2i(4, 5), Vector2i(7, 5)]
	var spots := BattleStage.spots(Vector2i(5, 5), Vector2i(6, 5), Vector2i.ONE,
		func(c: Vector2i) -> bool: return not walls.has(c))
	assert_eq(spots, [Vector2i(5, 5), Vector2i(6, 5)] as Array[Vector2i], "za drzewem nikt nie skacze")


func test_big_monster_does_not_move() -> void:
	var spots := BattleStage.spots(Vector2i(5, 5), Vector2i(5, 3), Vector2i(3, 1), _free)
	assert_eq(spots[1], Vector2i(5, 3))
	assert_eq(spots[0], Vector2i(5, 6))
