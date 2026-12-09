extends TestCase
## Czcionka gry (m6x11plus) ma wszystkie znaki tekstów, a motyw projektu używa jej w rozmiarze z UiStyle.

const TRANSLATIONS := "res://locale/translations.csv"
const THEME_SETTING := "gui/theme/custom"


func test_font_has_every_character_of_translations() -> void:
	var text := FileAccess.get_file_as_string(TRANSLATIONS)
	assert_false(text.is_empty(), "nie da się wczytać " + TRANSLATIONS)
	var missing := {}
	for i in text.length():
		var code := text.unicode_at(i)
		if code >= 32 and not UiStyle.FONT.has_char(code):
			missing[String.chr(code)] = true
	assert_eq(missing.keys(), [], "znaki spoza czcionki (zamień je, np. – na -, … na ...)")


func test_project_theme_uses_ui_style_font() -> void:
	var theme: Theme = load(ProjectSettings.get_setting(THEME_SETTING))
	assert_eq(theme.default_font, UiStyle.FONT, "domyślna czcionka motywu")
	assert_eq(theme.default_font_size, UiStyle.FONT_SIZE, "rozmiar czcionki motywu")


func test_line_height_matches_font() -> void:
	assert_eq(UiStyle.FONT.get_height(UiStyle.FONT_SIZE), UiStyle.LINE_HEIGHT, "wysokość linii")
