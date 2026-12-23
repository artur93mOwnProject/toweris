extends TestCase
## Przegrana kosztuje piątą część złota; lekcja cięcia ma też kwestię na pęknięty pancerz.

const HERO := preload("res://data/battlers/hero.tres")
const KING := preload("res://data/battlers/king_slime.tres")


func test_defeat_takes_a_fifth_of_gold_and_heals() -> void:
	var wallet := Wallet.new()
	wallet.add(58)
	var hero := Battler.new(HERO)
	hero.hp = 0
	DefeatPenalty.apply([hero] as Array[Battler], wallet)
	assert_eq(wallet.gold, 47, "58 - 11")
	assert_eq(hero.hp, hero.max_hp())


func test_empty_wallet_stays_empty() -> void:
	var wallet := Wallet.new()
	DefeatPenalty.apply([] as Array[Battler], wallet)
	assert_eq(wallet.gold, 0)


func test_broken_king_still_teaches_cleave() -> void:
	var hero := Battler.new(HERO)
	var king := Battler.new(KING)
	king.break_stance(hero)
	assert_eq(BattleRules.guard_lesson(hero, king, [hero] as Array[Battler]), KING.guard_lesson)
	for line in KING.guard_break_dialogue.lines:
		assert_translated(line.text)
