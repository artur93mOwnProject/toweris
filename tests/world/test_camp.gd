extends TestCase
## Obóz kandydatów: próba, noc przy ognisku, śmierć w namiocie i czerwony płatek, dopiero potem droga do stolicy.
## Cel na mapie prowadzi przez cały ciąg, a nikt nie stoi w dwóch miejscach naraz.

const KOHAKU := "res://scenes/world/kohaku.tscn"
const PASSAGE := "res://scenes/world/passage.tscn"
const CAMP := "res://scenes/world/camp.tscn"
const HOODED: Talk = preload("res://data/talks/camp_hooded.tres")
const BEARDED: Talk = preload("res://data/talks/camp_bearded.tres")
const TENT: Talk = preload("res://data/talks/camp_tent.tres")
const FIRE: Talk = preload("res://data/talks/camp_fire.tres")
const PETAL: Talk = preload("res://data/talks/camp_petal.tres")
const SIGNPOST: Talk = preload("res://data/talks/camp_signpost.tres")
const DUELIST := preload("res://scenes/monsters/hooded.tscn")

var _flags := {}


func before_each() -> void:
	_flags = {}


func test_goal_leads_through_the_whole_camp() -> void:
	assert_true(_exit_from(KOHAKU, PASSAGE) != null and not _exit_from(KOHAKU, PASSAGE).is_open(_has))
	_mark(["boar_rewarded", "capital_road_open"])
	assert_eq(_goals(KOHAKU)[0].cells, _exit_from(KOHAKU, PASSAGE).cells, "z Kohaku pod korzeń")
	_mark(["camp_reached"])
	assert_eq(_goal(), HOODED)
	assert_eq(_pick(HOODED).duel, DUELIST)
	_mark(["hooded_beaten"])
	assert_eq(_goal(), FIRE)
	assert_eq(_pick(HOODED).duel, null, "pojedynek tylko raz")
	assert_true(_pick(FIRE).passes_night and _pick(FIRE).rests)
	assert_false(_road().is_open(_has), "przed nocą droga zamknięta")
	_mark([_pick(FIRE).sets_flag])
	assert_eq(_goal(), TENT, "brodaty nie wyszedł z namiotu")
	assert_eq(_pick(PETAL), null, "najpierw rozmowa")
	_mark([_pick(TENT).sets_flag])
	assert_eq(_goal(), PETAL)
	_mark([_pick(PETAL).sets_flag])
	assert_true(_road().is_open(_has))
	assert_eq(_goal(), SIGNPOST, "cel wskazuje drogę do stolicy, a nie powrót do sztolni")


func test_carving_from_the_ruins_is_remembered() -> void:
	_mark(["camp_night", "camp_flower_gone"])
	var plain := _pick(PETAL)
	_mark(["ruins_carving_seen"])
	var reminded := _pick(PETAL)
	assert_true(reminded.dialogue.lines.size() > plain.dialogue.lines.size(), "bohater kojarzy kwiat z rzeźbą")
	assert_eq(reminded.sets_flag, plain.sets_flag, "historia idzie tak samo")


func test_night_flag_waits_for_the_dark() -> void:
	_mark(["capital_road_open", "hooded_beaten"])
	_pick(FIRE).apply(Inventory.new(), Wallet.new(), func(flag: String) -> void: _flags[flag] = true)
	assert_false(_has("camp_night"), "flagę ustawia Game.pass_night, gdy ekran jest czarny")


func test_duel_sets_the_story_flag() -> void:
	var fighter := DUELIST.instantiate() as Monster
	assert_eq(fighter.defeat_flag, "hooded_beaten")
	assert_true(fighter.spar, "przegrana próba nic nie kosztuje, a historia idzie dalej")
	fighter.free()


func test_nobody_is_in_two_places() -> void:
	for night: bool in [false, true]:
		_flags = {}
		_mark(["camp_night"] if night else [])
		var map := (load(CAMP) as PackedScene).instantiate()
		var talks := {}
		for person in map.get_children():
			if person is Townsperson and FlagGate.new(person.appears_with, person.leaves_with).is_open(_has):
				assert_false(talks.has(person.talk), "%s stoi dwa razy" % person.name)
				talks[person.talk] = true
		assert_eq(talks.size(), 3 if night else 4, "brodaty kandydat ginie w nocy")
		assert_eq(talks.has(BEARDED), not night)
		map.free()
	var kohaku := (load(KOHAKU) as PackedScene).instantiate()
	assert_eq((kohaku.get_node("Hooded") as Townsperson).leaves_with, "camp_reached", "nie czeka już w Kohaku")
	kohaku.free()


func test_rolls_can_still_be_solved_in_the_camp() -> void:
	_mark(["rolls_quest", "heard_ghost", "dog_clue", "capital_road_open"])
	assert_eq(_pick(HOODED).sets_flag, "rolls_solved")
	_mark(["rolls_solved"])
	assert_eq(_pick(HOODED).duel, DUELIST)


func test_evening_ends_with_the_night() -> void:
	var map := (load(CAMP) as PackedScene).instantiate()
	var evening := map.get_node("EveningLight") as EveningLight
	assert_true(evening.is_evening(_has))
	_mark(["camp_night"])
	assert_false(evening.is_evening(_has))
	map.free()


func test_every_line_is_translated() -> void:
	for talk: Talk in [HOODED, BEARDED, TENT, FIRE, PETAL, load("res://data/talks/camp_archer.tres"), load("res://data/talks/camp_miner.tres")]:
		for rule in talk.rules:
			for dialogue: Dialogue in [rule.dialogue, rule.after_duel]:
				if dialogue:
					for line in dialogue.lines:
						assert_translated(line.text, "obóz")
						assert_translated(line.speaker, "mówca")


func _mark(flags: Array) -> void:
	for flag: String in flags:
		_flags[flag] = true


func _has(flag: String) -> bool:
	return _flags.has(flag)


func _pick(talk: Talk) -> TalkRule:
	return talk.pick(TalkContext.new(_has))


func _goals(map: String) -> Array[MapGoal]:
	return GoalFinder.find(map, MapAtlas.info, TalkContext.new(_has))


## Talk jedynego celu w obozie.
func _goal() -> Talk:
	var goals := _goals(CAMP)
	assert_eq(goals.size(), 1, "jeden cel")
	return goals[0].talk if goals.size() == 1 else null


func _exit_from(map: String, target: String) -> MapInfo.Exit:
	for exit in MapAtlas.info(map).exits:
		if exit.target == target:
			return exit
	return null


func _road() -> MapInfo.Exit:
	return _exit_from(CAMP, "res://scenes/intro/demo_end.tscn")
