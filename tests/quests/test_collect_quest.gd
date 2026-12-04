extends TestCase
## Testy zadania zbierania (CollectQuest): kiedy aktywne, postęp i ukończenie.

var flags := {}
var quest: CollectQuest
var inventory: Inventory
var wood: Item


func before_each() -> void:
	flags = {}
	wood = Item.new()
	inventory = Inventory.new()
	quest = CollectQuest.new()
	quest.item = wood
	quest.amount = 3
	quest.active_flag = "quest"
	quest.done_flag = "done"


func _has_flag(flag: String) -> bool:
	return flags.has(flag)


func test_inactive_before_quest_flag() -> void:
	assert_false(quest.is_active(_has_flag))


func test_active_after_quest_until_done() -> void:
	flags["quest"] = true
	assert_true(quest.is_active(_has_flag))
	flags["done"] = true
	assert_false(quest.is_active(_has_flag))


func test_progress_counts_items_and_caps_at_amount() -> void:
	inventory.add(wood)
	inventory.add(Item.new())
	assert_eq(quest.progress(inventory), 1)
	for i in 4:
		inventory.add(wood)
	assert_eq(quest.progress(inventory), 3)


func test_complete_with_enough_items() -> void:
	inventory.add(wood)
	inventory.add(wood)
	assert_false(quest.is_complete(inventory))
	inventory.add(wood)
	assert_true(quest.is_complete(inventory))
