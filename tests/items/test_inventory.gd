extends TestCase
## Testy plecaka: lista rodzajów przedmiotów do menu.


func test_unique_lists_each_item_once_in_pickup_order() -> void:
	var inventory := Inventory.new()
	var wood := Item.new()
	var axe := Item.new()
	inventory.add(wood)
	inventory.add(axe)
	inventory.add(wood)
	var expected: Array[Item] = [wood, axe]
	assert_eq(inventory.unique(), expected)
	assert_eq(inventory.count(wood), 2)


func test_unique_of_empty_bag_is_empty() -> void:
	assert_true(Inventory.new().unique().is_empty())
