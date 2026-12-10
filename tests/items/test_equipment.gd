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
	assert_true(equipment.unequip(Item.Slot.WEAPON, inventory))
	assert_eq(equipment.weapon, null)
	assert_true(inventory.has(axe))
	assert_eq(equipment.attack_bonus(), 0)


func test_unequip_without_weapon_does_nothing() -> void:
	assert_false(equipment.unequip(Item.Slot.WEAPON, inventory))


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
	assert_eq(equipment.choices(Item.Slot.WEAPON, inventory), expected)


func test_weapon_choices_with_weapon_ends_with_remove() -> void:
	inventory.add(axe)
	equipment.equip(axe, inventory)
	var expected: Array[Item] = [null]
	assert_eq(equipment.choices(Item.Slot.WEAPON, inventory), expected, "null = zdejmij broń")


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


func _gear(slot: Item.Slot, defense: int) -> Item:
	var item := Item.new()
	item.slot = slot
	item.defense_bonus = defense
	return item


func test_each_slot_holds_its_own_item() -> void:
	var helmet := _gear(Item.Slot.HELMET, 1)
	var boots := _gear(Item.Slot.BOOTS, 2)
	inventory.add(helmet)
	inventory.add(boots)
	inventory.add(axe)
	equipment.equip(helmet, inventory)
	equipment.equip(boots, inventory)
	equipment.equip(axe, inventory)
	assert_eq(equipment.item_in(Item.Slot.HELMET), helmet)
	assert_eq(equipment.item_in(Item.Slot.BOOTS), boots)
	assert_eq(equipment.weapon, axe)
	assert_eq(equipment.item_in(Item.Slot.SHIELD), null)


func test_bonuses_add_up_from_all_slots() -> void:
	var helmet := _gear(Item.Slot.HELMET, 1)
	var armor := _gear(Item.Slot.ARMOR, 3)
	inventory.add(helmet)
	inventory.add(armor)
	equipment.equip(helmet, inventory)
	equipment.equip(armor, inventory)
	assert_eq(equipment.stat_bonus(&"defense_bonus"), 4)


func test_unequip_one_slot_leaves_others() -> void:
	var helmet := _gear(Item.Slot.HELMET, 1)
	inventory.add(helmet)
	inventory.add(axe)
	equipment.equip(helmet, inventory)
	equipment.equip(axe, inventory)
	assert_true(equipment.unequip(Item.Slot.HELMET, inventory))
	assert_eq(equipment.item_in(Item.Slot.HELMET), null)
	assert_eq(equipment.weapon, axe)
	assert_true(inventory.has(helmet))


func test_has_item_checks_every_slot() -> void:
	var amulet := _gear(Item.Slot.AMULET, 0)
	inventory.add(amulet)
	assert_false(equipment.has_item(amulet))
	equipment.equip(amulet, inventory)
	assert_true(equipment.has_item(amulet))
	assert_false(equipment.has_item(null))


func test_choices_list_only_matching_slot_without_repeats() -> void:
	var helmet := _gear(Item.Slot.HELMET, 1)
	inventory.add(helmet)
	inventory.add(helmet)
	inventory.add(axe)
	var expected: Array[Item] = [helmet]
	assert_eq(equipment.choices(Item.Slot.HELMET, inventory), expected, "dwie sztuki = jedna pozycja")


func test_weapon_shortcut_sets_slot() -> void:
	equipment.weapon = axe
	assert_eq(equipment.item_in(Item.Slot.WEAPON), axe)
	equipment.weapon = null
	assert_false(equipment.has_item(axe))
