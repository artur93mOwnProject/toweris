extends TestCase
## Egzamin w Wakabie bez okna: od wejścia do miasta, przez listę par i noc, do bramy labiryntu. Bohater idzie zawsze tam, gdzie prowadzi mapa;
## na każdym kroku jest dokładnie jeden główny cel i jedna podpowiedź na ekranie, także po przegranej próbie i wczytaniu gry.

const WAKABA := "res://scenes/world/wakaba.tscn"
const GUILD := "res://scenes/world/guild.tscn"
const ARENA := "res://scenes/world/arena.tscn"
const MAPS: Array[String] = [WAKABA, GUILD, ARENA]
## [mapa, rozmówca, flaga po tym kroku]
const STEPS := [
	[WAKABA, "wakaba_asebi", "asebi_met"], [WAKABA, "wakaba_nervous", "suzu_calmed"], [WAKABA, "wakaba_asebi", "queue_moved"],
	[GUILD, "wakaba_clerk", "exam_signed"], [GUILD, "guild_asebi", "bell_watched"], [GUILD, "guild_bell", "bell_struck"],
	[GUILD, "wakaba_clerk", "ring_open"], [ARENA, "wakaba_hammer", "candidate_hammer_beaten"], [ARENA, "arena_asebi", "ring_break"],
	[ARENA, "arena_red_hood", "candidate_archer_beaten"], [WAKABA, "wakaba_asebi", "leaves_seen"], [WAKABA, "wakaba_notice", "asebi_joined"],
]
const ANSWERS := [["scarf_truth", "suzu_calm_breath"], ["scarf_tease", "suzu_calm_shake"], ["scarf_silent", "suzu_calm_shake"]]

var _flags := {}
var _infos := {}


func before_each() -> void:
	_flags.clear()
	for flag in DevStart.from_args(PackedStringArray(["--wakaba"])).flags:
		_flags[flag] = true
	if _infos.is_empty():
		for path in MAPS:
			var root := (load(path) as PackedScene).instantiate()
			_infos[path] = MapInfo.read(root)
			root.free()


func _has(flag: String) -> bool:
	return _flags.has(flag)


func test_whole_day_from_the_gate_to_the_list_of_pairs() -> void:
	for answers: Array in ANSWERS:
		before_each()
		_flags["wakaba_reached"] = true
		for step: Array in STEPS:
			var rule := _only_goal(step[0], step[1])
			if rule == null:
				return
			if step[2] == "ring_open":
				_flags["bell_rang"] = true  # odezwał się, zanim bohater doszedł do lady
				rule = _only_goal(step[0], step[1])
			if rule.duel:
				assert_true(rule.sets_flag.is_empty(), "%s: przegrana nie może posunąć fabuły" % step[1])
				assert_true(rule.duel_lost != null and rule.after_duel != null, "%s: kwestie po walce" % step[1])
				assert_eq(_only_goal(step[0], step[1]), rule, "po przegranej ta sama próba")
				var fighter := rule.duel.instantiate() as Monster
				assert_eq(fighter.defeat_flag, step[2])
				assert_true(fighter.trial)
				fighter.free()
			else:
				assert_eq(rule.sets_flag, step[2])
			for choice in rule.dialogue.choices:
				if answers.has(choice.flag):
					_flags[choice.flag] = true
			_flags[step[2]] = true
		assert_eq(_only_goal(WAKABA, "wakaba_asebi").sets_flag, "exam_dawn", "zostaje pójść spać")


func test_dawn_leads_through_the_ring_to_the_labyrinth() -> void:
	_flags["wakaba_reached"] = true
	_flags["bell_rang"] = true
	for step: Array in STEPS:
		_flags[step[2]] = true
	var night := _only_goal(WAKABA, "wakaba_asebi")
	assert_true(night.passes_night and night.rests)
	_flags["exam_dawn"] = true
	_only_goal(ARENA, "wakaba_ring_warden")
	_flags["labyrinth_open"] = true
	_only_goal(ARENA, "arena_asebi")
	_flags["labyrinth_entered"] = true
	assert_eq(_goal_talks().size(), 0, "dalej prowadzi labirynt")
	assert_eq(_hints(), ["QUEST_DAWN_MAZE"] as Array[String])


func test_gate_opens_only_for_the_pairs() -> void:
	var arena := (load(ARENA) as PackedScene).instantiate()
	var gate := arena.get_node("ExitLabyrinth") as MapExit
	assert_eq(gate.open_flag, "labyrinth_open")
	assert_true(gate.locked_dialogue != null)
	assert_eq((arena.get_node("LabyrinthRoots") as RootGate).calm_flag, gate.open_flag, "korzenie i przejście otwierają się razem")
	var scene := arena.get_node("SendOff") as SendOff
	for pair in scene.pairs:
		assert_eq(pair.size(), 2)
		for who in pair:
			var person := arena.get_node_or_null(who) as Townsperson
			assert_true(person != null, "%s jest na placu" % who)
			assert_eq([person.appears_with, person.leaves_with], [scene.needs_flag, scene.done_flag], who)
	arena.free()


func test_friend_remembers_the_answer() -> void:
	var asebi := load("res://data/talks/wakaba_asebi.tres") as Talk
	var heard := {}
	for answers: Array in ANSWERS:
		before_each()
		for flag: String in ["asebi_met", "queue_moved", "candidate_archer_beaten", answers[0]]:
			_flags[flag] = true
		heard[asebi.pick(TalkContext.new(_has)).dialogue.resource_path] = true
	assert_eq(heard.size(), ANSWERS.size(), "każda odpowiedź ma własny ciąg dalszy")


func test_nobody_skips_the_queue() -> void:
	_flags["wakaba_reached"] = true
	for name: String in ["wakaba_clerk", "guild_bell", "wakaba_notice"]:
		var rule := (load("res://data/talks/%s.tres" % name) as Talk).pick(TalkContext.new(_has))
		assert_true(rule.sets_flag.is_empty(), name)


func test_everybody_present_has_something_to_say() -> void:
	_flags["wakaba_reached"] = true
	for step: Array in [["", "", "wakaba_reached"]] + STEPS:
		_flags[step[2]] = true
		if step[2] == "bell_struck":
			_flags["bell_rang"] = true
		for path in MAPS:
			for spot: MapInfo.Spot in _infos[path].spots:
				if spot.is_present(_has):
					assert_true(spot.talk.pick(TalkContext.new(_has)) != null, "%s milczy po %s" % [spot.talk.resource_path.get_file(), step[2]])


## Jedyny główny cel dnia; sprawdza też drogę do niego z każdej mapy i jedną podpowiedź na ekranie.
func _only_goal(path: String, talk: String) -> TalkRule:
	var talks := _goal_talks()
	assert_eq(talks, ["%s:%s" % [path.get_file(), talk]] as Array[String])
	assert_eq(_hints().size(), 1, "podpowiedzi: %s" % [_hints()])
	for from in MAPS:
		var goals := GoalFinder.find(from, func(map: String) -> MapInfo: return _infos.get(map, MapInfo.new()), TalkContext.new(_has))
		assert_eq(goals.size(), 1, "z mapy %s" % from.get_file())
	return (load("res://data/talks/%s.tres" % talk) as Talk).pick(TalkContext.new(_has))


func _goal_talks() -> Array[String]:
	var found: Array[String] = []
	for path in MAPS:
		for spot: MapInfo.Spot in _infos[path].spots:
			var rule := spot.talk.pick(TalkContext.new(_has))
			if spot.is_present(_has) and rule and not rule.side and rule.marker in [TalkRule.Marker.QUEST, TalkRule.Marker.TURN_IN]:
				found.append("%s:%s" % [path.get_file(), spot.talk.resource_path.get_file().get_basename()])
	return found


func _hints() -> Array[String]:
	var texts: Array[String] = []
	for quest: HuntQuest in Game.HUNTS:
		if quest.is_active(_has):
			texts.append(quest.goal_text)
	return texts
