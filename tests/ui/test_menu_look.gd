extends TestCase
## Testy wspólnego wyglądu menu: każdy przedmiot ma ikonę, kafelek i rodzaj, a każde ustawienie ikonę, nazwę i opis.

const ITEMS := "res://data/items/"


func test_every_item_has_an_icon_and_a_kind() -> void:
	for file in ResourceLoader.list_directory(ITEMS):
		var item := load(ITEMS + file) as Item
		assert_true(item.icon != null, file)
		assert_eq(ItemLook.tile(item).get_size(), Vector2.ONE * ItemLook.SIDE, file)
		_assert_translated(ItemLook.kind_key(item))


func test_tile_is_made_once() -> void:
	var potion := load(ITEMS + "potion.tres") as Item
	assert_eq(ItemLook.tile(potion), ItemLook.tile(potion))


func test_color_tells_what_the_item_is_for() -> void:
	assert_eq(ItemLook.tint(load(ITEMS + "axe.tres")), Petal.COLORS[Petal.Kind.BLADE])
	assert_eq(ItemLook.tint(load(ITEMS + "potion.tres")), Petal.COLORS[Petal.Kind.SOURCE])
	assert_eq(ItemLook.tint(load(ITEMS + "parcel.tres")), ItemLook.STORY)


func test_every_system_row_has_an_icon_and_a_description() -> void:
	var files: Array = SettingRows.ICONS.values()
	files.append_array(SystemPage.ROW_ICONS.values())
	for file: String in files:
		assert_true(ResourceLoader.exists(SystemPage.ICONS % file), file)
		_assert_translated("SYSTEM_INFO_" + file.to_upper())


func _assert_translated(key: String) -> void:
	for locale in ["en", "pl"]:
		assert_ne(TranslationServer.get_translation_object(locale).get_message(key), &"", "%s: %s" % [locale, key])
