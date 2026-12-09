extends TestCase
## Testy plecaka (Inventory), zakładania broni (Equipment) i premii do ataku w walce (Battler).

var inventory: Inventory
var equipment: Equipment
var axe: Item
var sword: Item
var potion: Item


func before_each() -> void:
	inventory = Inventory.new()
	equipment = Equipment.new()
	axe = _weapon(2)
	sword = _weapon(4)
	potion = Item.new()


func _weapon(bonus: int) -> Item:
	var item := Item.new()
	item.slot = Item.Slot.WEAPON
	item.attack_bonus = bonus
	return item


func test_equip_moves_weapon_from_inventory() -> void:
	inventory.add(axe)
	assert_true(equipment.equip(axe, inventory))
	assert_eq(equipment.weapon, axe)
	assert_false(inventory.has(axe), "założona broń nie leży w plecaku")
	assert_eq(equipment.attack_bonus(), 2)


func test_equip_swaps_previous_weapon_back_to_inventory() -> void:
	inventory.add(axe)
	inventory.add(sword)
	equipment.equip(axe, inventory)
	equipment.equip(sword, inventory)
	assert_eq(equipment.weapon, sword)
	assert_true(inventory.has(axe))


func test_cannot_equip_item_not_in_inventory() -> void:
	assert_false(equipment.equip(axe, inventory))
	assert_eq(equipment.weapon, null)


func test_cannot_equip_non_weapon() -> void:
	inventory.add(potion)
	assert_false(equipment.equip(potion, inventory))
	assert_true(inventory.has(potion))


func test_unequip_returns_weapon_to_inventory() -> void:
	inventory.add(axe)
	equipment.equip(axe, inventory)
	assert_true(equipment.unequip_weapon(inventory))
	assert_eq(equipment.weapon, null)
	assert_true(inventory.has(axe))
	assert_eq(equipment.attack_bonus(), 0)


func test_unequip_without_weapon_does_nothing() -> void:
	assert_false(equipment.unequip_weapon(inventory))


func test_inventory_lists_items_for_slot() -> void:
	inventory.add(axe)
	inventory.add(potion)
	var weapons := inventory.for_slot(Item.Slot.WEAPON)
	assert_eq(weapons.size(), 1)
	assert_eq(weapons[0], axe)


func test_battler_attack_includes_weapon_bonus() -> void:
	var stats := BattlerStats.new()
	stats.damage_min = 4
	stats.damage_max = 6
	var hero := Battler.new(stats)
	inventory.add(axe)
	hero.equipment.equip(axe, inventory)
	assert_eq(hero.damage_min(), 6)
	assert_eq(hero.damage_max(), 8)


func test_weapon_choices_without_weapon_lists_only_inventory() -> void:
	inventory.add(axe)
	inventory.add(potion)
	var expected: Array[Item] = [axe]
	assert_eq(equipment.weapon_choices(inventory), expected)


func test_weapon_choices_with_weapon_ends_with_remove() -> void:
	inventory.add(axe)
	equipment.equip(axe, inventory)
	var expected: Array[Item] = [null]
	assert_eq(equipment.weapon_choices(inventory), expected, "null = zdejmij broń")


func test_attack_preview_with_other_weapon() -> void:
	var stats := BattlerStats.new()
	stats.damage_min = 4
	stats.damage_max = 6
	var hero := Battler.new(stats)
	assert_eq(hero.damage_with(axe), Vector2i(6, 8))
	inventory.add(axe)
	hero.equipment.equip(axe, inventory)
	assert_eq(hero.damage_with(sword), Vector2i(8, 10))
	assert_eq(hero.damage_with(null), Vector2i(4, 6), "podgląd zdjęcia broni")
