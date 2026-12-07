extends TestCase
## Testy miejsc kwiatu: nowa umiejętność trafia sama w wolne miejsce, wybór z listy, opróżnianie, przenoszenie,
## zamknięte pierścienie i zasada etapu (niższy etap pasuje wyżej, wyższy nigdy niżej).


func _skill(petal := Petal.Kind.BLADE, stage := 0) -> Skill:
	var skill := Skill.new()
	skill.petal = petal
	skill.stage = stage
	return skill


func test_learning_fills_free_places_of_open_rings() -> void:
	var loadout := SkillLoadout.new()
	var blades: Array[Skill] = [_skill(), _skill(), _skill()]
	for skill in blades:
		loadout.learn(skill)
	assert_eq(loadout.known.size(), 3)
	assert_eq(loadout.prepared, [blades[0], blades[1]] as Array[Skill], "nasiono: 2 miejsca w płatku")
	assert_false(loadout.is_prepared(blades[2]), "trzecia znana, ale bez miejsca")
	var more := _skill()
	loadout.learn(more, 1)
	assert_eq(loadout.at(Petal.Kind.BLADE, 1, 0), more, "kiełek otwiera kolejny pierścień")


func test_learning_twice_changes_nothing() -> void:
	var loadout := SkillLoadout.new()
	var skill := _skill()
	loadout.learn(skill)
	loadout.learn(skill)
	assert_eq(loadout.known.size(), 1)
	assert_eq(loadout.prepared.size(), 1)


func test_lower_stage_fits_higher_ring_but_not_back() -> void:
	assert_true(SkillLoadout.fits(_skill(Petal.Kind.BLADE, 0), Petal.Kind.BLADE, 2))
	assert_true(SkillLoadout.fits(_skill(Petal.Kind.BLADE, 2), Petal.Kind.BLADE, 2))
	assert_false(SkillLoadout.fits(_skill(Petal.Kind.BLADE, 2), Petal.Kind.BLADE, 1))
	assert_false(SkillLoadout.fits(_skill(Petal.Kind.SHIELD, 0), Petal.Kind.BLADE, 0), "inny płatek")


func test_choices_list_fitting_known_skills() -> void:
	var loadout := SkillLoadout.new()
	var low := _skill()
	var high := _skill(Petal.Kind.BLADE, 1)
	var shield := _skill(Petal.Kind.SHIELD)
	for skill in [low, high, shield]:
		loadout.learn(skill, 1)
	assert_eq(loadout.choices(Petal.Kind.BLADE, 0), [low] as Array[Skill])
	assert_eq(loadout.choices(Petal.Kind.BLADE, 1), [low, high] as Array[Skill])


func test_place_moves_skill_and_empty_clears() -> void:
	var loadout := SkillLoadout.new()
	var skill := _skill()
	loadout.learn(skill, 3)
	assert_eq(loadout.at(Petal.Kind.BLADE, 0, 0), skill)
	assert_true(loadout.place(Petal.Kind.BLADE, 3, 1, skill, 3))
	assert_eq(loadout.at(Petal.Kind.BLADE, 0, 0), null, "przeniesiona, nie skopiowana")
	assert_eq(loadout.at(Petal.Kind.BLADE, 3, 1), skill)
	assert_true(loadout.place(Petal.Kind.BLADE, 3, 1, null, 3))
	assert_false(loadout.is_prepared(skill), "puste miejsce: umiejętność znana, poza walką")
	assert_true(loadout.known.has(skill))


func test_place_refuses_locked_ring_unknown_and_wrong_stage() -> void:
	var loadout := SkillLoadout.new()
	var skill := _skill()
	loadout.learn(skill)
	assert_false(loadout.place(Petal.Kind.BLADE, 1, 0, skill, 0), "pierścień kiełka zamknięty")
	assert_false(loadout.place(Petal.Kind.BLADE, 0, 0, _skill(), 0), "nieznana")
	var high := _skill(Petal.Kind.BLADE, 2)
	loadout.learn(high, 2)
	assert_false(loadout.place(Petal.Kind.BLADE, 1, 0, high, 2), "etap pąka nie wejdzie na kiełek")
	assert_true(loadout.place(Petal.Kind.BLADE, 2, 0, high, 2))
