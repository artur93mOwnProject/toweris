extends TestCase
## Karczma w Kohaku: odpoczynek za 5 zł leczy drużynę; wypoczętym i bez złota nic się nie sprzedaje.

const INN: Inn = preload("res://data/traders/kohaku_inn.tres")
const HERO: BattlerStats = preload("res://data/battlers/hero.tres")


func test_rest_restores_hp_and_sp_for_five_gold() -> void:
	var hero := Battler.new(HERO)
	hero.hp = 0
	hero.sp = 1
	var wallet := _wallet(12)
	assert_true(_rest(hero).buy(wallet))
	assert_eq([hero.hp, hero.sp, wallet.gold], [hero.max_hp(), hero.max_sp(), 7])


func test_rested_hero_pays_nothing() -> void:
	var wallet := _wallet(12)
	assert_eq(_rest(Battler.new(HERO)).refusal(wallet), RestOffer.RESTED)
	assert_false(_rest(Battler.new(HERO)).buy(wallet))
	assert_eq(wallet.gold, 12)


func test_no_gold_no_bed() -> void:
	var hero := Battler.new(HERO)
	hero.hp = 3
	assert_false(_rest(hero).buy(_wallet(4)))
	assert_eq(hero.hp, 3)


func _rest(hero: Battler) -> Offer:
	return INN.offers([hero] as Array[Battler], Inventory.new())[0]


func _wallet(gold: int) -> Wallet:
	var wallet := Wallet.new()
	wallet.add(gold)
	return wallet
