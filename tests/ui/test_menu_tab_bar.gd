extends TestCase
## Testy paska zakładek: równy odstęp między wstążkami w każdym języku i cały rząd między literami klawiszy.

const BAR_WIDTH := 464.0  ## papier menu
const MIN_GAP := 6.0


func test_gaps_are_equal_in_every_language() -> void:
	for locale in ["en", "pl"]:
		var translation := TranslationServer.get_translation_object(locale)
		var titles: Array[String] = []
		for key in MenuTabBar.TITLES:
			titles.append(translation.get_message(key))
		var widths := MenuTabBar.ribbon_widths(titles)
		var lefts := MenuTabBar.ribbon_lefts(widths, BAR_WIDTH)
		var gap := lefts[1] - lefts[0] - widths[0]
		assert_true(gap >= MIN_GAP, "%s: odstęp %.0f" % [locale, gap])
		for i in range(1, titles.size()):
			assert_eq(lefts[i] - lefts[i - 1] - widths[i - 1], gap, "%s: %s" % [locale, titles[i]])
		assert_true(lefts[0] >= MenuTabBar.SIDE and lefts[-1] + widths[-1] <= BAR_WIDTH - MenuTabBar.SIDE, locale)
