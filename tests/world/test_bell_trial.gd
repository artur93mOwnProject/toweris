extends TestCase
## Próba dzwonu: punkty i próg, kołysanie, kto zdaje i dokąd idzie, a walka z młotem tylko na arenie.

const GUILD := preload("res://scenes/world/guild.tscn")
const ARENA := preload("res://scenes/world/arena.tscn")
const HALL_FLAGS: Array[String] = ["wakaba_reached", "asebi_met", "suzu_calmed", "queue_moved", "exam_signed", "bell_watched", "bell_struck",
		"bell_rang", "ring_open", "candidate_hammer_beaten", "ring_break", "candidate_archer_beaten"]


func test_a_hundred_points_pass() -> void:
	assert_false(BellScore.passed(99))
	assert_true(BellScore.passed(100))


func test_counter_climbs_and_stops_at_the_score() -> void:
	assert_eq(BellScore.shown(142, 0.0), 0)
	var before := 0
	for i in 12:
		var now := BellScore.shown(142, BellScore.COUNT_TIME * i / 11.0)
		assert_true(now >= before, "licznik nie cofa się")
		before = now
	assert_eq(BellScore.shown(142, 9.0), 142)
	assert_eq(BellScore.bar_part(999), 1.0, "pasek nie wychodzi poza ramkę")


func test_stronger_strike_sways_longer_and_ends_at_rest() -> void:
	assert_eq(BellSway.frames(BellScore.power(0)), [] as Array[int], "cisza: dzwon ani drgnie")
	var before := 0
	for score: int in [64, 101, 188, 999]:
		var frames := BellSway.frames(BellScore.power(score))
		assert_true(frames.size() > before, "%d punktów" % score)
		assert_eq(frames[-1], BellSway.REST)
		assert_true(frames.all(func(f: int) -> bool: return f >= 0 and f <= BellSway.REST * 2))
		before = frames.size()


func test_the_bell_lets_the_hero_pass() -> void:
	var guild := GUILD.instantiate()
	assert_true(BellScore.passed((guild.get_node("BellTrial") as BellTrial).hero_score))
	assert_true((guild.get_node("BellRang") as WalkAwayMoment).lead_time > BellBoard.WILD_TIME, "wynik widać, zanim ruszy rozmowa")
	guild.free()


func test_who_fails_goes_home_and_the_hammer_goes_to_the_ring() -> void:
	var guild := GUILD.instantiate()
	var trial := guild.get_node("BellTrial") as BellTrial
	var failed := 0
	for turn in trial.turns:
		assert_true(guild.get_node_or_null(turn.person) is Townsperson, "%s jest w sali" % turn.person)
		assert_eq(turn.leaves == BellTurn.Leaves.HOME, not BellScore.passed(turn.score), turn.person)
		failed += int(not BellScore.passed(turn.score))
		if turn.person == "WakabaHammer":
			assert_eq(turn.leaves, BellTurn.Leaves.TO_ARENA)
		var stays_after := FlagGate.new((guild.get_node(turn.person) as Townsperson).appears_with, (guild.get_node(turn.person) as Townsperson).leaves_with)
		var watched := func(flag: String) -> bool: return flag in ["queue_moved", "bell_watched"]
		assert_eq(stays_after.is_open(watched), turn.leaves == BellTurn.Leaves.STAYS, "%s po powrocie do sali" % turn.person)
	assert_true(failed > 0 and failed < trial.turns.size(), "ktoś zdaje, ktoś odpada")
	guild.free()


## Pojedynek zaczyna się tylko na arenie: w sali nikt obecny nie ma go w rozmowie, na żadnym kroku dnia.
func test_no_duel_starts_in_the_hall() -> void:
	for path: PackedScene in [GUILD, ARENA]:
		var root := path.instantiate()
		var duels := 0
		for i in HALL_FLAGS.size() + 1:
			var set_flags := HALL_FLAGS.slice(0, i)
			var has := func(flag: String) -> bool: return set_flags.has(flag)
			for spot in MapInfo.read(root).spots:
				var rule := spot.talk.pick(TalkContext.new(has)) if spot.is_present(has) else null
				duels += int(rule != null and rule.duel != null)
		assert_eq(duels > 0, path == ARENA, root.name)
		root.free()
