extends TestCase
## Testy przygotowanych umiejętności: najwyżej 2 w płatku, nowe trafiają tam same, kolejność nauki.


func _skills(count: int, petal := Petal.Kind.BLADE) -> Array[Skill]:
	var result: Array[Skill] = []
	for i in count:
		var skill := Skill.new()
		skill.petal = petal
		result.append(skill)
	return result


func test_each_petal_holds_two() -> void:
	var loadout := SkillLoadout.new()
	var blades := _skills(3)
	var shields := _skills(2, Petal.Kind.SHIELD)
	for skill in blades + shields:
		loadout.learn(skill)
	assert_eq(loadout.known.size(), 5)
	assert_eq(loadout.prepared.size(), 4, "2 ostrza + 2 tarcze")
	assert_false(loadout.is_prepared(blades[2]), "trzecie ostrze czeka poza walką")
	assert_true(loadout.is_full(Petal.Kind.BLADE))
	assert_false(loadout.is_full(Petal.Kind.ROOT))


func test_learning_twice_changes_nothing() -> void:
	var loadout := SkillLoadout.new()
	var skill := Skill.new()
	loadout.learn(skill)
	loadout.learn(skill)
	assert_eq(loadout.known.size(), 1)
	assert_eq(loadout.prepared.size(), 1)


func test_toggle_swaps_inside_petal_and_keeps_learning_order() -> void:
	var loadout := SkillLoadout.new()
	var all := _skills(3)
	for skill in all:
		loadout.learn(skill)
	assert_false(loadout.toggle(all[2]), "pełny płatek: najpierw coś odłóż")
	assert_true(loadout.toggle(all[0]), "odłożenie")
	assert_true(loadout.toggle(all[2]))
	assert_true(loadout.toggle(all[1]))
	assert_true(loadout.toggle(all[0]))
	assert_eq(loadout.prepared[0], all[0], "wraca na swoje miejsce z kolejności nauki")
	assert_eq(loadout.prepared[1], all[2])


func test_full_petal_does_not_block_another() -> void:
	var loadout := SkillLoadout.new()
	for skill in _skills(2):
		loadout.learn(skill)
	var thorn := _skills(1, Petal.Kind.THORN)[0]
	loadout.learn(thorn)
	assert_true(loadout.is_prepared(thorn))


func test_unknown_skill_cannot_be_prepared() -> void:
	var loadout := SkillLoadout.new()
	assert_false(loadout.toggle(Skill.new()))
	assert_eq(loadout.prepared.size(), 0)
