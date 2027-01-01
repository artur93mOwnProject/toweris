extends TestCase
## Haczyki dema: noc w południe po siekierze, komora Higana i prośba o komentarz.


func test_dark_noon_plays_once_after_the_axe() -> void:
	var none := func(_flag: String) -> bool: return false
	var seen := func(flag: String) -> bool: return flag == DarkNoon.DONE
	assert_true(DarkNoon.starts_on(DarkNoon.TRIGGER, none))
	assert_false(DarkNoon.starts_on("quest_firewood", none), "inna flaga")
	assert_false(DarkNoon.starts_on(DarkNoon.TRIGGER, seen), "tylko raz")


func test_new_lines_are_translated() -> void:
	for dialogue: Dialogue in [DarkNoon.DARK, DarkNoon.LIGHT, HiganCellar.DIALOGUE]:
		for line in dialogue.lines:
			assert_translated(line.text, "kwestia")
	for key in ["DEMO_FEEDBACK", "DEMO_FEEDBACK_CONTINUE", "DEMO_FEEDBACK_OPEN"]:
		assert_translated(key, "prośba o komentarz")


func test_feedback_offers_the_page_only_with_an_address() -> void:
	assert_eq(FeedbackCard.hint_key(""), "DEMO_FEEDBACK_CONTINUE")
	assert_eq(FeedbackCard.hint_key("https://example.org"), "DEMO_FEEDBACK_OPEN")
