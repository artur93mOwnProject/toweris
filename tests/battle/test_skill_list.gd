extends TestCase
## Lista umiejętności w walce: w każdym języku nazwa i koszt SP mieszczą się obok siebie na ekranie.

const DIR := "res://data/skills/"


func test_every_skill_name_fits_next_to_its_cost() -> void:
	var skills: Array[Skill] = []
	for file in ResourceLoader.list_directory(DIR):
		skills.append(load(DIR + file) as Skill)
	var locale := TranslationServer.get_locale()
	for language in ["en", "pl"]:
		TranslationServer.set_locale(language)
		var width := FlowerMenu.list_width(skills)
		assert_true(width <= FlowerMenu.LIST_MAX_WIDTH, "%s: lista potrzebuje %d px" % [language, width])
	TranslationServer.set_locale(locale)
