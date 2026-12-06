extends TestCase
## Testy przygotowanych umiejętności: najwyżej 8 w walce, nowe trafiają tam same, kolejność nauki.


func _skills(count: int) -> Array[Skill]:
	var result: Array[Skill] = []
	for i in count:
		result.append(Skill.new())
	return result


func test_learned_skills_are_prepared_until_full() -> void:
	var loadout := SkillLoadout.new()
	var all := _skills(SkillLoadout.MAX + 2)
	for skill in all:
		loadout.learn(skill)
	assert_eq(loadout.known.size(), SkillLoadout.MAX + 2)
	assert_eq(loadout.prepared.size(), SkillLoadout.MAX)
	assert_true(loadout.is_full())
	assert_false(loadout.is_prepared(all[-1]), "dziewiąta czeka poza walką")


func test_learning_twice_changes_nothing() -> void:
	var loadout := SkillLoadout.new()
	var skill := Skill.new()
	loadout.learn(skill)
	loadout.learn(skill)
	assert_eq(loadout.known.size(), 1)
	assert_eq(loadout.prepared.size(), 1)


func test_toggle_swaps_and_keeps_learning_order() -> void:
	var loadout := SkillLoadout.new()
	var all := _skills(SkillLoadout.MAX + 1)
	for skill in all:
		loadout.learn(skill)
	assert_false(loadout.toggle(all[-1]), "pełny zestaw: najpierw coś odłóż")
	assert_true(loadout.toggle(all[0]), "odłożenie")
	assert_false(loadout.is_prepared(all[0]))
	assert_true(loadout.toggle(all[-1]))
	assert_eq(loadout.prepared[-1], all[-1])
	assert_true(loadout.toggle(all[1]))
	assert_true(loadout.toggle(all[0]))
	assert_eq(loadout.prepared[0], all[0], "wraca na swoje miejsce z kolejności nauki")


func test_unknown_skill_cannot_be_prepared() -> void:
	var loadout := SkillLoadout.new()
	assert_false(loadout.toggle(Skill.new()))
	assert_eq(loadout.prepared.size(), 0)
