extends TestCase
## Droga od końca prologu do Kohaku: mycie w stawie, śniadanie z mamą, paczka u starca, karczma.
## Każdy krok wynika z poprzedniego, a cel w rogu ekranu zawsze mówi, co teraz.

const GOALS: Array[HuntQuest] = [
	preload("res://data/quests/wash_up.tres"), preload("res://data/quests/breakfast.tres"),
	preload("res://data/quests/ask_shopkeeper.tres"), preload("res://data/quests/parcel.tres"),
]
const STEPS := {"pond_wash": "washed_up", "mom": "sent_to_shop", "shopkeeper": "quest_parcel", "innkeeper": "parcel_delivered"}
const HOME := "res://scenes/world/home.tscn"

var _flags := {}


func before_each() -> void:
	_flags = {"quest_firewood": true, "firewood_collected": true, "king_slime_defeated": true, "prologue_done": true}


func _has(flag: String) -> bool:
	return _flags.has(flag)


func _pick(who: String) -> TalkRule:
	var talk: Talk = load("res://data/talks/%s.tres" % who)
	return talk.pick(TalkContext.new(_has, func(_item: Item) -> bool: return false))


func _goals() -> Array[String]:
	var texts: Array[String] = []
	for goal in GOALS:
		if goal.is_active(_has):
			assert_translated(goal.goal_text)
			texts.append(goal.goal_text)
	return texts


func test_every_step_shows_one_goal_and_opens_the_next() -> void:
	for who: String in STEPS:
		assert_eq(_goals().size(), 1, "jeden cel przed: " + who)
		var rule := _pick(who)
		assert_eq(rule.sets_flag, STEPS[who], who)
		assert_true(rule.marker != TalkRule.Marker.NONE, "znacznik prowadzi do: " + who)
		_flags[rule.sets_flag] = true
	assert_eq(_goals().size(), 0)


func test_shopkeeper_waits_for_moms_word() -> void:
	assert_true(_pick("shopkeeper").gives_item == null, "bez rozmowy z mamą nie wie o wyprawie")


func test_wash_is_the_map_goal_after_the_prologue() -> void:
	var goals := GoalFinder.find(HOME, MapAtlas.info, TalkContext.new(_has, func(_item: Item) -> bool: return false))
	assert_eq(goals.size(), 1)
	assert_true(goals[0].talk.resource_path.ends_with("pond_wash.tres"))


func test_older_save_with_the_parcel_skips_the_new_steps() -> void:
	_flags["quest_parcel"] = true
	assert_eq(_goals(), ["QUEST_PARCEL_GOAL"] as Array[String])
	assert_true(_pick("pond_wash") == null, "mycie już nie czeka")
	assert_eq(_pick("mom").marker, TalkRule.Marker.NONE)
