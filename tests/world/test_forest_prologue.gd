extends TestCase
## Test fabuły prologu na mapie lasu (forest_1.tscn, ustawia ją tools/maps/setup_forest_prologue.gd):
## strażnicy przy kłodach, zasadzka King Slime przy wyjściu z lasu po zebraniu drewna, brak wejścia do drzewa.

const FOREST := preload("res://scenes/world/forest_1.tscn")
const FIREWOOD_QUEST := preload("res://data/quests/firewood.tres")

var _map: Node


func before_each() -> void:
	_map = FOREST.instantiate()


func after_each() -> void:
	_map.free()


func test_every_log_has_standing_guard() -> void:
	var logs := 0
	for child in _map.get_children():
		if child is Interactable and child.name.begins_with("FallenLog"):
			logs += 1
			var guard: Monster = child.guard
			assert_true(guard != null, "%s bez strażnika" % child.name)
			if guard:
				assert_false(guard.wander, "%s: strażnik nie krąży" % child.name)
				assert_false(guard.defeat_flag.is_empty(), "%s: strażnik pamięta pokonanie" % child.name)
			assert_true(child.guarded_dialogue != null, "%s: dialog strażnika" % child.name)
	assert_eq(logs, FIREWOOD_QUEST.amount, "tyle kłód, ile drewna w zadaniu")


func test_king_slime_ambush_after_firewood() -> void:
	var ambush := _map.get_node("KingSlimeAmbush") as Ambush
	var king := _map.get_node("KingSlime") as Monster
	assert_eq(ambush.monster, king)
	assert_eq(ambush.trigger_flag, FIREWOOD_QUEST.done_flag)
	assert_true(king.ambush_only, "ukryty do zasadzki")
	assert_false(king.defeat_flag.is_empty(), "pokonany nie wraca")
	assert_true(king.defeat_dialogue != null)


func test_ambush_is_due_until_king_is_defeated() -> void:
	var ambush := _map.get_node("KingSlimeAmbush") as Ambush
	var flags: Array[String] = []
	var has := func(flag: String) -> bool: return flags.has(flag)
	assert_false(ambush.is_due(has), "przed zebraniem drewna")
	flags.append(FIREWOOD_QUEST.done_flag)
	assert_true(ambush.is_due(has), "po zebraniu drewna")
	assert_true(ambush.is_due(has), "po przegranej czeka dalej")
	flags.append(ambush.monster.defeat_flag)
	assert_false(ambush.is_due(has), "po wygranej już nie")


func test_forest_has_only_exit_home() -> void:
	var exits: Array[String] = []
	for child in _map.get_children():
		if child is MapExit:
			exits.append(child.target_map)
	assert_eq(exits, ["res://scenes/world/home.tscn"] as Array[String], "las to ślepa polana")
