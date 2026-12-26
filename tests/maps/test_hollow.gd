extends TestCase
## Rozdział Kohaku: droga do sztolni, bursztyn i Stary Odyniec, od przyjęcia zadań do nagród.

const KOHAKU := "res://scenes/world/kohaku.tscn"
const HOLLOW := "res://scenes/world/hollow.tscn"
const HEART := "res://scenes/world/hollow_3.tscn"
const AMBER: Item = preload("res://data/items/amber.tres")
const BOOTS: Item = preload("res://data/items/leather_boots.tres")
const QUEST: CollectQuest = preload("res://data/quests/amber.tres")
const HUNT: HuntQuest = preload("res://data/quests/old_boar.tres")
const KEEPER: Talk = preload("res://data/talks/amber_keeper.tres")
const FOREMAN: Talk = preload("res://data/talks/foreman.tres")
const MINER_WOMAN: Talk = preload("res://data/talks/miner_woman.tres")
const POTION: Item = preload("res://data/items/potion.tres")
const VEIN: Talk = preload("res://data/talks/amber_vein.tres")

var _flags := {}
var _inventory: Inventory
var _wallet: Wallet


func before_each() -> void:
	_flags = {"parcel_delivered": true}
	_inventory = Inventory.new()
	_wallet = Wallet.new()


func _has(flag: String) -> bool:
	return _flags.has(flag)


func _talk(talk: Talk) -> TalkRule:
	var rule := talk.pick(TalkContext.new(_has))
	rule.apply(_inventory, _wallet, func(flag: String) -> void: _flags[flag] = true)
	return rule


func test_foreman_waits_until_the_parcel_is_delivered() -> void:
	_flags.clear()
	assert_eq(_talk(FOREMAN).marker, TalkRule.Marker.NONE)
	assert_false(_has("quest_boar"))


func test_foreman_opens_the_mine() -> void:
	var exits := MapAtlas.info(KOHAKU).exits.filter(func(e: MapInfo.Exit) -> bool: return e.target == HOLLOW)
	assert_eq(exits.size(), 1)
	assert_false(exits[0].is_open(_has))
	assert_eq(_talk(FOREMAN).marker, TalkRule.Marker.QUEST)
	assert_true(exits[0].is_open(_has))


func test_keeper_wants_amber_only_when_the_mine_is_open() -> void:
	assert_eq(_talk(KEEPER).marker, TalkRule.Marker.NONE)
	_talk(FOREMAN)
	assert_eq(_talk(KEEPER).marker, TalkRule.Marker.QUEST)


func test_amber_is_only_picked_for_the_quest() -> void:
	assert_false(_talk(VEIN).marks_done)
	assert_eq(_inventory.count(AMBER), 0)


func test_amber_quest_pays_once() -> void:
	_flags["quest_boar"] = true
	assert_eq(_talk(KEEPER).marker, TalkRule.Marker.QUEST)
	assert_true(QUEST.is_active(_has))
	for i in QUEST.amount:
		assert_false(QUEST.is_complete(_inventory))
		assert_true(_talk(VEIN).marks_done)
	assert_true(QUEST.is_complete(_inventory))
	_flags[QUEST.done_flag] = true
	assert_true(_talk(KEEPER).ends_mission())
	assert_eq(_inventory.count(AMBER), 0)
	assert_eq(_wallet.gold, 30)
	assert_true(_talk(KEEPER).trader != null, "po zadaniu uczy ognia")
	assert_eq(_wallet.gold, 30)


func test_boar_quest_gives_the_boots_once() -> void:
	assert_eq(_talk(FOREMAN).marker, TalkRule.Marker.QUEST)
	assert_true(HUNT.is_active(_has))
	_flags["old_boar_defeated"] = true
	assert_false(HUNT.is_active(_has))
	assert_eq(_talk(FOREMAN).marker, TalkRule.Marker.TURN_IN)
	assert_eq(_inventory.count(BOOTS), 1)
	_talk(FOREMAN)
	assert_eq(_inventory.count(BOOTS), 1)


func test_boar_beaten_before_asking_still_counts() -> void:
	_flags["old_boar_defeated"] = true
	assert_eq(_talk(FOREMAN).marker, TalkRule.Marker.TURN_IN)


func test_hollow_has_enough_amber_and_the_boar() -> void:
	var map := (load(HOLLOW) as PackedScene).instantiate()
	var veins := {}
	for child in map.get_children():
		if child is Interactable and child.talk == VEIN:
			veins[child.done_flag] = true
	map.free()
	assert_eq(veins.size(), QUEST.amount, "każda żyła ma własną flagę")
	map = (load(HEART) as PackedScene).instantiate()
	var boars := map.get_children().filter(func(c: Node) -> bool: return c is Monster and c.defeat_flag == HUNT.done_flag)
	assert_eq(boars.size(), 1, "odyniec czeka na dnie")
	map.free()


func test_silence_pays_once_and_truth_thanks_once() -> void:
	_flags.merge({"old_boar_defeated": true, "boar_rewarded": true, "foreman_silent": true})
	assert_eq(_talk(FOREMAN).marker, TalkRule.Marker.TURN_IN)
	assert_eq(_talk(FOREMAN).marker, TalkRule.Marker.NONE)
	assert_eq(_wallet.gold, 25)
	assert_eq(_talk(MINER_WOMAN).marker, TalkRule.Marker.NONE, "za milczenie nikt nie dziękuje")
	_flags.erase("foreman_silent")
	_flags["foreman_truth"] = true
	assert_eq(_talk(FOREMAN).marker, TalkRule.Marker.NONE)
	assert_eq(_talk(MINER_WOMAN).marker, TalkRule.Marker.TURN_IN)
	assert_eq(_talk(MINER_WOMAN).marker, TalkRule.Marker.NONE)
	assert_eq(_inventory.count(POTION), 1)


func test_choices_set_different_flags() -> void:
	for path: String in ["tired_boar", "foreman_reward"]:
		var choices := (load("res://data/dialogues/%s.tres" % path) as Dialogue).choices
		assert_eq(choices.size(), 2, path)
		assert_true(choices[0].flag != choices[1].flag and not choices[0].flag.is_empty(), path)
