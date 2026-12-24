extends TestCase
## Testy układu ekranu walki: karty drużyny w prawym dolnym rogu, kolejne jedna nad drugą.

const VIEW := Vector2(480, 270)


func test_first_card_sits_in_bottom_right_corner() -> void:
	var at := BattleHud.card_position(VIEW, 0)
	assert_eq(at + PartyCard.SIZE, VIEW - BattleHud.CARD_MARGIN, "prawy dolny róg karty przy marginesie")


func test_next_cards_stack_upward_with_a_gap() -> void:
	var first := BattleHud.card_position(VIEW, 0)
	var second := BattleHud.card_position(VIEW, 1)
	assert_eq(second.x, first.x, "w jednej kolumnie")
	assert_eq(first.y - second.y, PartyCard.SIZE.y + BattleHud.CARD_GAP, "nad poprzednią, z odstępem")


func test_full_party_fits_on_screen() -> void:
	assert_true(BattleHud.card_position(VIEW, Battle.MAX_PARTY - 1).y >= 0.0, "cała drużyna mieści się na ekranie")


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
