extends TestCase
## Zadania poboczne w Kohaku na prawdziwych danych rozmów: da się je zacząć i skończyć każdą odpowiedzią.

var _flags := {}


func _has(flag: String) -> bool:
	return _flags.has(flag)


## Rozmowa jak w grze: pasująca reguła, odpowiedź `answer` (gdy jest wybór), skutki. Zwraca regułę.
func _talk(who: String, answer := 0) -> TalkRule:
	var talk: Talk = load("res://data/talks/%s.tres" % who)
	var rule := talk.pick(TalkContext.new(_has, func(_item: Item) -> bool: return false))
	if not rule.dialogue.choices.is_empty():
		_flags[rule.dialogue.choices[answer].flag] = true
	rule.apply(Inventory.new(), Wallet.new(), func(flag: String) -> void: _flags[flag] = true)
	return rule


func _start(flags: Array[String]) -> void:
	_flags.clear()
	for flag in flags:
		_flags[flag] = true


## Zadanie da się przejść przed odyńcem i po nim, a jego cel w rogu znika na końcu.
func _finishes(quest: String, steps: Array[String], ending: String, reward: Callable) -> void:
	var goal: HuntQuest = load("res://data/quests/%s.tres" % quest)
	for before: Array[String] in [["quest_boar"] as Array[String], ["quest_boar", "old_boar_defeated", "boar_freed"] as Array[String]]:
		for answer in 2:
			_start(before)
			for i in steps.size():
				var rule := _talk(steps[i], answer)
				assert_true(rule.side and rule.marker != TalkRule.Marker.NONE, "%s: krok %d nie posuwa zadania" % [quest, i])
				assert_false(rule.ends_mission(), "%s: krok %d to jeszcze nie koniec" % [quest, i])
				assert_true(goal.is_active(_has), "%s: cel w rogu po kroku %d" % [quest, i])
			var last := _talk(ending)
			assert_true(reward.call(last) and last.ends_mission(), "%s: nagroda" % quest)
			assert_false(goal.is_active(_has), "%s skończone" % quest)
			assert_false(_talk(ending).side, "%s: nagroda tylko raz" % quest)


func test_lamp() -> void:
	_finishes("miners_lamp", ["miner_woman", "miners_lamp"], "miner_woman",
			func(rule: TalkRule) -> bool: return rule.gives_item != null)


func test_song() -> void:
	_start(["quest_boar"])
	for who: String in ["bard", "miner_man", "resin_collector", "grandmother"]:
		assert_false(_talk(who).ends_mission(), "%s: jeszcze nie koniec" % who)
	for answer in 2:
		var flags := _flags.duplicate()
		assert_eq(_talk("bard", answer).gives_gold, 20)
		assert_false(_talk("bard").side, "nagroda tylko raz")
		_flags = flags


func test_rolls() -> void:
	_finishes("baker_rolls", ["baker", "dog", "boy", "hooded"], "baker", func(rule: TalkRule) -> bool: return rule.gives_gold == 15)


func test_hooded_girl_admits_only_after_both_clues() -> void:
	_start(["quest_boar"])
	for who: String in ["baker", "dog"]:
		_talk(who)
	assert_eq(_talk("hooded").marker, TalkRule.Marker.NONE)


func test_side_quests_do_not_hide_the_main_goal() -> void:
	const KOHAKU := "res://scenes/world/kohaku.tscn"
	_start(["parcel_delivered", "quest_parcel", "prologue_done"])
	var goals := GoalFinder.find(KOHAKU, MapAtlas.info, TalkContext.new(_has, func(_item: Item) -> bool: return false))
	var foreman := MapAtlas.info(KOHAKU).spots.filter(func(spot: MapInfo.Spot) -> bool: return spot.talk.resource_path.ends_with("foreman.tres"))
	assert_true(goals.any(func(goal: MapGoal) -> bool: return goal.cells.position == foreman[0].cell), "Sztygar jest celem")
	assert_false(goals.any(func(goal: MapGoal) -> bool: return goal.cells.position == Vector2i(25, 20)), "bard nie zasłania głównego celu")


func test_goal_follows_a_walking_person() -> void:
	var talk := Talk.new()
	var person := MapGoal.new(Rect2i(1, 1, 1, 1), TalkRule.Marker.TURN_IN, talk)
	var way := MapGoal.new(Rect2i(5, 5, 2, 1), TalkRule.Marker.TURN_IN)
	var places: Dictionary[Talk, Vector2i] = {talk: Vector2i(3, 4)}
	for goal: MapGoal in [person, way]:
		goal.follow(places)
	assert_eq(person.cells, Rect2i(3, 4, 1, 1))
	assert_eq(way.cells, Rect2i(5, 5, 2, 1), "przejście zostaje na miejscu")
