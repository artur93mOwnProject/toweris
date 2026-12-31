extends TestCase
## Fabuła labiryntu bez okna: podejście do strażnika, para w kłopotach i kolejność rozmów.

var _flags := {}


func before_each() -> void:
	_flags.clear()


func _has(flag: String) -> bool:
	return _flags.has(flag)


func _pick(talk: String) -> TalkRule:
	return (load("res://data/talks/%s.tres" % talk) as Talk).pick(TalkContext.new(_has))


func test_approach_happens_once_and_only_nearby() -> void:
	var moment := ApproachMoment.new()
	moment.spot = Vector2i(10, 10)
	moment.distance = 3
	moment.needs_flag = "labyrinth_entered"
	moment.sets_flag = "guardian_seen"
	assert_false(moment.is_due(Vector2i(10, 13), _has), "jeszcze nie ta część")
	_flags["labyrinth_entered"] = true
	assert_false(moment.is_due(Vector2i(14, 10), _has))
	assert_true(moment.is_due(Vector2i(13, 13), _has))
	_flags["guardian_seen"] = true
	assert_false(moment.is_due(Vector2i(10, 11), _has))
	moment.free()


func test_both_answers_leave_the_pair_reachable() -> void:
	var meet := _pick("maze_moku")
	assert_eq(meet.sets_flag, "pair_met")
	assert_eq(meet.dialogue.choices.map(func(c: DialogueChoice) -> String: return c.flag), ["pair_lifting", "pair_left"])
	_flags["pair_met"] = true
	for answer: String in ["pair_lifting", "pair_left"]:
		_flags[answer] = true
		assert_true(_pick("maze_trap").duel != null, "%s: korzeń można podnieść także po odmowie" % answer)
		_flags.erase(answer)


func test_root_fights_back_and_a_loss_costs_nothing() -> void:
	_flags["pair_met"] = true
	var rule := _pick("maze_trap")
	var root := rule.duel.instantiate() as Monster
	assert_eq(root.defeat_flag, "pair_helped")
	var terms := FightTerms.new(root.spar, root.trial, root.forgiving)
	var party: Array[Battler] = [null, null]
	assert_eq(terms.fighters(party).size(), 2, "podnoszą we dwóch")
	assert_true(terms.is_free())
	assert_false(terms.is_done(false), "po przegranej korzeń dalej trzyma")
	assert_true(terms.is_done(true))
	assert_true(rule.sets_flag.is_empty(), "liczy się tylko wygrana")
	assert_true(rule.after_duel != null and rule.duel_lost != null)
	root.free()


func test_gift_is_given_once() -> void:
	_flags["pair_met"] = true
	_flags["pair_helped"] = true
	var gift := _pick("maze_goro")
	assert_true(gift.gives_gold > 0)
	_flags[gift.sets_flag] = true
	assert_eq(_pick("maze_goro").gives_gold, 0)


func test_every_line_is_translated() -> void:
	for file in DirAccess.get_files_at("res://data/dialogues"):
		if not (file.begins_with("maze_") or file.begins_with("lost_") or file.begins_with("dawn_")):
			continue
		var dialogue := load("res://data/dialogues/" + file) as Dialogue
		for line in dialogue.lines:
			assert_translated(line.text, file)
			if not line.is_narration():
				assert_translated(line.speaker, file)
		for choice in dialogue.choices:
			assert_translated(choice.text, file)
