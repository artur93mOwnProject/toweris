extends TestCase
## Testy użycia mikstury i portfela drużyny.

const POTION := preload("res://data/items/potion.tres")
const STONE := preload("res://data/items/throwing_stone.tres")


func _hero(hp: int) -> Battler:
	var stats := BattlerStats.new()
	stats.max_hp = 40
	var hero := Battler.new(stats)
	hero.hp = hp
	return hero


func _bag(count: int) -> Inventory:
	var bag := Inventory.new()
	for i in count:
		bag.add(POTION)
	return bag


func test_potion_heals_and_one_is_used_up() -> void:
	var hero := _hero(5)
	var bag := _bag(2)
	assert_eq(ItemUse.apply(POTION, hero, bag), POTION.heal_amount)
	assert_eq(hero.hp, 5 + POTION.heal_amount)
	assert_eq(bag.count(POTION), 1)


func test_healing_stops_at_max_hp() -> void:
	var hero := _hero(37)
	assert_eq(ItemUse.apply(POTION, hero, _bag(1)), 3)
	assert_eq(hero.hp, 40)


func test_full_hp_or_fallen_keeps_the_potion() -> void:
	for hp in [40, 0]:
		var bag := _bag(1)
		assert_false(ItemUse.can_use(POTION, _hero(hp)))
		assert_eq(ItemUse.apply(POTION, _hero(hp), bag), 0)
		assert_eq(bag.count(POTION), 1)


func test_nothing_happens_without_a_potion() -> void:
	var hero := _hero(5)
	assert_eq(ItemUse.apply(POTION, hero, _bag(0)), 0)
	assert_eq(hero.hp, 5)


func test_usable_lists_each_kind_once() -> void:
	var bag := _bag(2)
	bag.add(preload("res://data/items/firewood.tres"))
	assert_eq(bag.usable(), [POTION] as Array[Item])


func test_wallet_collects_gold() -> void:
	var wallet := Wallet.new()
	wallet.add(3)
	wallet.add(25)
	wallet.add(-5)
	assert_eq(wallet.gold, 28)


func test_stone_is_thrown_even_at_full_hp() -> void:
	var bag := Inventory.new()
	bag.add(STONE)
	var target := _hero(40)
	assert_true(ItemUse.can_use(STONE, _hero(40)))
	assert_eq(ItemUse.apply(STONE, target, bag), 0, "kamienia nie wypija się")
	var hit := ItemUse.throw_at(STONE, target, bag, RandomNumberGenerator.new())
	assert_true(hit.damage >= STONE.throw_min and hit.damage <= STONE.throw_max)
	assert_eq(target.hp, 40 - hit.damage)
	assert_false(bag.has(STONE))
	assert_eq(ItemUse.throw_at(STONE, target, bag, RandomNumberGenerator.new()), null)


func test_armour_blocks_the_stone() -> void:
	var bag := Inventory.new()
	bag.add(STONE)
	var king := Battler.new(preload("res://data/battlers/king_slime.tres"))
	var hit := ItemUse.throw_at(STONE, king, bag, RandomNumberGenerator.new())
	assert_true(hit.blocked)
	assert_eq(king.hp, king.max_hp())
	assert_false(bag.has(STONE), "odbity kamień przepada")


func test_texts_are_translated() -> void:
	for key in [POTION.display_name, POTION.description, "ITEM_HEALS", "ITEM_HP_FULL", "BATTLE_USES_ITEM",
			"BATTLE_GOLD_GAINED", "BAG_GOLD"]:
		assert_translated(key)
