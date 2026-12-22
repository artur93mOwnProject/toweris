extends TestCase
## Testy kupowania: sklep i nauczyciel (Offer), portfel i dane z data/traders/.

const POTION := preload("res://data/items/potion.tres")
const AXE := preload("res://data/items/axe.tres")
const TWIN_CUT := preload("res://data/skills/twin_cut.tres")
const HERO_STATS := preload("res://data/battlers/hero.tres")
const SHOP := preload("res://data/traders/erabara_shop.tres")
const TEACHER := preload("res://data/traders/erabara_hunter.tres")


func _wallet(gold: int) -> Wallet:
	var wallet := Wallet.new()
	wallet.add(gold)
	return wallet


func _item(item: Item, price: int, bag: Inventory, equipped := false) -> ItemOffer:
	return ItemOffer.new(item, price, bag, func(_i: Item) -> bool: return equipped)


func test_exact_gold_buys_and_empties_wallet() -> void:
	var bag := Inventory.new()
	var wallet := _wallet(8)
	assert_true(_item(POTION, 8, bag).buy(wallet))
	assert_eq(wallet.gold, 0)
	assert_eq(bag.count(POTION), 1)


func test_too_little_gold_changes_nothing() -> void:
	var bag := Inventory.new()
	var wallet := _wallet(7)
	var offer := _item(POTION, 8, bag)
	assert_eq(offer.refusal(wallet), Offer.NO_GOLD)
	assert_false(offer.buy(wallet))
	assert_eq(wallet.gold, 7)
	assert_false(bag.has(POTION))


func test_gear_is_sold_once() -> void:
	var bag := Inventory.new()
	var wallet := _wallet(100)
	var offer := _item(AXE, 20, bag)
	assert_true(offer.buy(wallet))
	assert_false(offer.buy(wallet))
	assert_eq(_item(AXE, 20, Inventory.new(), true).refusal(wallet), ItemOffer.OWNED, "siekiera na bohaterze")
	assert_eq(wallet.gold, 80)


func test_lesson_teaches_skill_once() -> void:
	var hero := Battler.new(HERO_STATS)
	var wallet := _wallet(100)
	var offer := LessonOffer.new(TWIN_CUT, 30, hero)
	assert_true(offer.buy(wallet))
	assert_true(hero.skills.is_prepared(TWIN_CUT), "nowy cios trafia do kwiatu")
	assert_eq(offer.refusal(wallet), LessonOffer.KNOWN)
	assert_false(offer.buy(wallet))
	assert_eq(wallet.gold, 70)


func test_respec_returns_every_spent_point() -> void:
	var hero := Battler.new(HERO_STATS)
	hero.learn(TWIN_CUT)
	hero.skill_points = 7
	for i in SkillLoadout.MAX_RANK:
		SkillTreeRules.raise(hero, TWIN_CUT)
	assert_eq(hero.skill_points, 1)
	var wallet := _wallet(25)
	assert_true(RespecOffer.new(10, hero).buy(wallet))
	assert_eq(hero.skill_points, 7)
	assert_eq(hero.skills.rank(TWIN_CUT), 0)
	assert_true(hero.skills.is_prepared(TWIN_CUT), "umiejętność zostaje")
	assert_eq(wallet.gold, 15)


func test_respec_without_ranks_costs_nothing() -> void:
	var wallet := _wallet(25)
	var offer := RespecOffer.new(10, Battler.new(HERO_STATS))
	assert_eq(offer.refusal(wallet), RespecOffer.NOTHING)
	assert_false(offer.buy(wallet))
	assert_eq(wallet.gold, 25)


func test_village_traders_offer_priced_goods() -> void:
	var hero := Battler.new(HERO_STATS)
	hero.gain_xp(10)
	var nothing_worn := func(_i: Item) -> bool: return false
	var goods := SHOP.offers(hero, Inventory.new(), nothing_worn)
	var lessons := TEACHER.offers(hero, Inventory.new(), nothing_worn)
	assert_eq(goods.size(), 3)
	assert_eq(lessons.size(), 4)
	for offer: Offer in goods + lessons:
		assert_true(offer.price > 0, offer.title())
	assert_eq(lessons.back().price, 20, "cena cofania rośnie z poziomem (2. poziom)")
	assert_translated(SHOP.title)
	assert_translated(TEACHER.title)


func test_texts_are_translated() -> void:
	for key in ["TRADE_PRICE", "TRADE_HINT", Offer.NO_GOLD, ItemOffer.OWNED, ItemOffer.OWNED + "_TAG",
			"SHOP_IN_BAG", "SHOP_BOUGHT", LessonOffer.KNOWN, LessonOffer.KNOWN + "_TAG", LessonOffer.TOO_EARLY,
			LessonOffer.TOO_EARLY + "_TAG", "TEACH_RESET", "TEACH_RESET_DESC", "TEACH_RESET_DONE",
			RespecOffer.NOTHING, RespecOffer.NOTHING + "_TAG", "ITEM_STONE", "ITEM_STONE_DESC", "ITEM_THROWS",
			"BATTLE_THROWS"]:
		assert_translated(key)
