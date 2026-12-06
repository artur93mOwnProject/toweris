extends TestCase
## Testy ucieczki przez przytrzymanie: trzeba trzymać pełną sekundę, puszczenie zeruje postęp.


func test_fires_once_after_full_hold() -> void:
	var hold := FleeHold.new()
	assert_false(hold.update(true, 0.5))
	assert_almost(hold.progress, 0.5)
	assert_true(hold.update(true, 0.5), "sekunda trzymania")
	assert_false(hold.update(true, 0.5), "dalsze trzymanie nie ucieka drugi raz")


func test_release_resets() -> void:
	var hold := FleeHold.new()
	hold.update(true, 0.9)
	hold.update(false, 0.016)
	assert_almost(hold.progress, 0.0)
	assert_false(hold.update(true, 0.5), "liczy od nowa")
