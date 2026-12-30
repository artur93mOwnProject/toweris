extends TestCase
## Test karty umiejętności w walce: z najdłuższym opisem w każdym języku kończy się nad listą umiejętności.

const HERO_STATS := preload("res://data/battlers/hero.tres")
const SKILLS := "res://data/skills/"
const SCREEN_HEIGHT := 270.0


func test_card_never_covers_the_longest_list() -> void:
	var list_top := SCREEN_HEIGHT - FlowerMenu.LIST_BOTTOM - FlowerMenu.MAX_ROWS * FlowerMenu.ROW_HEIGHT - FlowerMenu.PADDING.y * 2
	var hero := Battler.new(HERO_STATS)
	var before := TranslationServer.get_locale()
	for locale in ["en", "pl"]:
		TranslationServer.set_locale(locale)
		for file in ResourceLoader.list_directory(SKILLS):
			if load(SKILLS + file) == HERO_STATS.crux_skill:  # ma własny klawisz, na liście go nie ma
				continue
			var card := SkillCard.new()
			(Engine.get_main_loop() as SceneTree).root.add_child(card)
			for missing in ["", "SKILL_NOT_ENOUGH_SP", "SKILL_NEEDS_BLADE"]:
				card.show_skill(load(SKILLS + file), hero, missing)
				var bottom := card.position.y + card.size.y
				assert_true(bottom <= list_top, "%s %s %s: %.0f > %.0f" % [locale, file, missing, bottom, list_top])
			card.free()
	TranslationServer.set_locale(before)
