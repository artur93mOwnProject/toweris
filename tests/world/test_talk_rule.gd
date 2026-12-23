extends TestCase


func test_turn_in_and_chapter_end_finish_a_mission() -> void:
	var rule := TalkRule.new()
	assert_false(rule.ends_mission())
	rule.marker = TalkRule.Marker.QUEST
	assert_false(rule.ends_mission(), "przyjęcie zadania to nie koniec")
	rule.marker = TalkRule.Marker.TURN_IN
	assert_true(rule.ends_mission())
	rule.marker = TalkRule.Marker.NONE
	rule.chapter_end = "CHAPTER_END_PROLOGUE"
	assert_true(rule.ends_mission())


func test_gold_reward_goes_to_the_wallet() -> void:
	var rule := TalkRule.new()
	rule.gives_gold = 15
	var wallet := Wallet.new()
	wallet.add(5)
	rule.apply(Inventory.new(), wallet, func(_flag: String) -> void: pass)
	assert_eq(wallet.gold, 20)
