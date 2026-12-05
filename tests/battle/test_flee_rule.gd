extends TestCase
## Testy ucieczki: połowa szans na start, każda porażka podnosi szansę, w końcu ucieczka pewna.


func test_first_try_is_a_coin_flip() -> void:
	assert_almost(FleeRule.chance(0), 0.5)
	assert_true(FleeRule.succeeds(0, 0.49))
	assert_false(FleeRule.succeeds(0, 0.5))


func test_each_failure_raises_the_chance() -> void:
	assert_true(FleeRule.chance(1) > FleeRule.chance(0))
	assert_almost(FleeRule.chance(2), 1.0)
	assert_almost(FleeRule.chance(5), 1.0, 0.0001, "nie więcej niż pewność")
	assert_true(FleeRule.succeeds(2, 0.999))
