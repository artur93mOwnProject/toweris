extends TestCase
## Testy układu ekranu walki: karty drużyny w prawym dolnym rogu, kolejne jedna nad drugą.

const VIEW := Vector2(480, 270)


func test_first_card_sits_in_bottom_right_corner() -> void:
	var at := BattleHud.card_position(VIEW, 0)
	assert_eq(at + PartyCard.SIZE, VIEW - BattleHud.CARD_MARGIN, "prawy dolny róg karty przy marginesie")


func test_party_cards_stack_with_the_first_hero_on_top() -> void:
	var first := BattleHud.card_position(VIEW, 0, 2)
	var second := BattleHud.card_position(VIEW, 1, 2)
	assert_eq(second + PartyCard.COMPACT_SIZE, VIEW - BattleHud.CARD_MARGIN, "ostatnia w rogu")
	assert_eq(second.x, first.x, "w jednej kolumnie")
	assert_eq(second.y - first.y, PartyCard.COMPACT_SIZE.y + BattleHud.CARD_GAP, "pierwsza nad nią")


func test_two_cards_stay_below_the_feet_of_the_fighters() -> void:
	assert_true(BattleHud.card_position(VIEW, 0, 2).y >= BattleArena.SCREEN_LOW, "karty nie zasłaniają walczących")


func test_full_party_fits_on_screen() -> void:
	assert_true(BattleHud.card_position(VIEW, 0, Battle.MAX_PARTY).y >= 0.0, "cała drużyna mieści się na ekranie")


func test_targets_read_left_to_right_then_top_down() -> void:
	assert_true(BattleHud._reads_before(Vector2(10, 50), Vector2(20, 0)), "najpierw lewy")
	assert_true(BattleHud._reads_before(Vector2(20, 0), Vector2(20, 50)), "w tej samej kolumnie wyższy")
	assert_false(BattleHud._reads_before(Vector2(20, 50), Vector2(20, 0)))


func test_intent_icon_sits_over_its_monster_when_the_name_is_hidden() -> void:
	assert_eq(BattlerTag.intent_offset(false).x, 0.0, "nad głową, nie obok sąsiada")
	assert_true(BattlerTag.intent_offset(true).x > BattlerTag.BAR_WIDTH / 2.0, "przy wyborze celu za paskiem HP")


func test_party_card_counts_poison_turns() -> void:
	var hero := Battler.new(load("res://data/battlers/hero.tres"))
	assert_eq(PartyCard.poison_text(hero), "", "zdrowy: bez licznika")
	hero.status.add(StatusSet.Kind.POISONED, 3, 4)
	assert_eq(PartyCard.poison_text(hero), "3")
	hero.status.end_turn()
	assert_eq(PartyCard.poison_text(hero), "2")
