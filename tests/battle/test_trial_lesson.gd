extends TestCase
## Przegrana próba uczy (TrialLesson): słabszy bohater dorasta do egzaminu, silniejszy nic za przegraną nie dostaje.


func test_weak_hero_grows_until_he_can_win() -> void:
	var hero := BattleSim.hero_at(4)
	var losses := 0
	while TrialLesson.xp_for(hero.level) > 0:
		hero.gain_xp(TrialLesson.xp_for(hero.level))
		losses += 1
	assert_eq(hero.level, TrialLesson.ENOUGH_LEVEL)
	assert_true(losses <= 6, "przegranych do nadrobienia: %d" % losses)


func test_strong_hero_learns_nothing_from_losing() -> void:
	assert_eq(TrialLesson.xp_for(TrialLesson.ENOUGH_LEVEL), 0)
