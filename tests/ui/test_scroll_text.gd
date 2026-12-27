extends TestCase
## Testy opisów, które nie wychodzą z okienka: przewijanie i wszystkie opisy umiejętności i rzeczy w obu językach.


func test_short_text_stays() -> void:
	assert_eq(AutoScroll.offset_at(100.0, 0.0), 0)


func test_long_text_waits_moves_and_returns() -> void:
	var overflow := 36.0
	var moving := overflow / AutoScroll.SPEED
	assert_eq(AutoScroll.offset_at(AutoScroll.HOLD_TOP * 0.9, overflow), 0, "najpierw czas na początek")
	assert_eq(AutoScroll.offset_at(AutoScroll.HOLD_TOP + moving / 2.0, overflow), 18)
	assert_eq(AutoScroll.offset_at(AutoScroll.HOLD_TOP + moving + 1.0, overflow), 36, "cały koniec widać")
	assert_eq(AutoScroll.offset_at(AutoScroll.HOLD_TOP + moving + AutoScroll.HOLD_BOTTOM + 0.1, overflow), 0, "od nowa")


func test_only_whole_lines_are_visible() -> void:
	assert_eq(ScrollText.visible_height(UiStyle.LINE_HEIGHT * 2 + 7.0), UiStyle.LINE_HEIGHT * 2)
	assert_eq(ScrollText.visible_height(5.0), UiStyle.LINE_HEIGHT, "co najmniej jeden wiersz")


func test_every_description_can_be_read_to_the_end() -> void:
	for locale in ["en", "pl"]:
		var translation := TranslationServer.get_translation_object(locale)
		for path in _descriptions():
			var view := ScrollText.new(Rect2(0, 0, 172, 40))
			view.text = translation.get_message(path)
			assert_false(view.text.is_empty(), path)
			var lines := UiStyle.FONT.get_multiline_string_size(view.text, HORIZONTAL_ALIGNMENT_LEFT, 172,
					UiStyle.FONT_SIZE).y / UiStyle.FONT.get_height(UiStyle.FONT_SIZE)
			if lines > 2.5:
				assert_true(view.overflow() >= UiStyle.LINE_HEIGHT * 0.5, "%s %s: długi opis się przewija" % [locale, path])
			view.free()


func _descriptions() -> Array[String]:
	var keys: Array[String] = []
	for folder in ["res://data/skills", "res://data/items"]:
		for file in ResourceLoader.list_directory(folder):
			keys.append(load(folder.path_join(file)).get("description"))
	return keys
