extends TestCase
## Część 3 egzaminu: skład par, dialogi i to, że każda droga kończy się tak samo dobrze.

const MAP := preload("res://scenes/world/tree_door.tscn")
const OFFER := preload("res://data/dialogues/door3_offer.tres")

var _map: Node


func before_each() -> void:
	_map = MAP.instantiate()


func after_each() -> void:
	_map.free()


func test_both_pairs_are_on_the_map() -> void:
	var trial := _map.get_node("LeafTrial") as LeafTrial
	assert_eq(trial.turns.size(), 2)
	for turn in trial.turns:
		assert_eq(turn.people.size(), 2)
		for person in turn.people:
			assert_true(_map.get_node(person) is Townsperson, person)
		for index in turn.passes:
			assert_true(index in [0, 1])


func test_goro_and_moku_come_only_when_they_were_helped() -> void:
	for person: String in ["WakabaMinersChild", "WakabaMossHood"]:
		assert_eq((_map.get_node(person) as Townsperson).appears_with, "pair_helped")
	for person: String in ["WakabaHigan", "WakabaSash", "DoorAsebi"]:
		assert_eq((_map.get_node(person) as Townsperson).appears_with, "")


func test_every_scene_has_its_dialogue() -> void:
	for part: String in ["arrive", "pair", "alone", "suzu", "rules", "offer_call", "offer", "verdict", "passed", "scarf",
			"fits", "card", "parting", "quiet", "torika", "petal"]:
		assert_true(ResourceLoader.exists(LeafTrial.SAY % part), part)


func test_three_answers_with_their_own_flag_and_reply() -> void:
	assert_eq(OFFER.choices.map(func(c: DialogueChoice) -> String: return c.flag), ["leaf_taken", "leaf_given", "leaf_together"])
	for choice in OFFER.choices:
		assert_translated(choice.text)
		assert_false(choice.reply.is_empty())


func test_way_down_opens_with_the_licence() -> void:
	var exit := _map.get_node("ExitWakaba") as MapExit
	assert_eq([exit.open_flag, exit.spawn_cell], ["licence_earned", Vector2i(34, 20)])


func test_leaf_lands_exactly_on_its_place() -> void:
	assert_eq(PinMoment.leaf_offset(PinMoment.PIN_AT), Vector2.ZERO)
	assert_eq(PinMoment.leaf_offset(PinMoment.PIN_AT + 5.0), Vector2.ZERO)
	assert_true(PinMoment.leaf_offset(0.0).y < -PinMoment.LETTERBOX, "zaczyna wysoko")
