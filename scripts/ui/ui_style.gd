class_name UiStyle
extends RefCounted
## Wspólny wygląd okienek gry (walka, dialogi, później menu i sklep): kolory, czcionka, panele.
## Tymczasowo prosty styl pierwszych Final Fantasy; zmiana tutaj zmienia wszystkie okienka.

const FONT_SIZE := 10
const TITLE_FONT_SIZE := 40
const OUTLINE_SIZE := 4
const BORDER_WIDTH := 2
const CORNER_RADIUS := 3

const COLOR_WINDOW := Color("1d2f8a")
const COLOR_BORDER := Color("e8ecff")
const COLOR_TEXT := Color.WHITE
const COLOR_HIGHLIGHT := Color("ffe066")  # aktywny wybór, imię mówcy
const COLOR_DISABLED := Color("9aa0b5")  # np. bohater bez przytomności
const COLOR_NARRATION := Color("d8e2ff")  # tekst narratora
const COLOR_OUTLINE := Color("101830")  # obrys liczb, ciemne tło pod okienkami


## Tło okienka: kolor okna z jasną ramką.
static func window_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = COLOR_WINDOW
	style.border_color = COLOR_BORDER
	style.set_border_width_all(BORDER_WIDTH)
	style.set_corner_radius_all(CORNER_RADIUS)
	return style


## Okienko z ramką w podanym prostokącie (jeszcze bez rodzica).
static func make_panel(rect: Rect2) -> Panel:
	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel", window_style())
	panel.position = rect.position
	panel.size = rect.size
	return panel


static func make_label(text: String, color := COLOR_TEXT) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", FONT_SIZE)
	label.add_theme_color_override("font_color", color)
	return label


## Ciemny obrys liter: tekst czytelny na obrazie (intro, liczby obrażeń).
static func add_outline(label: Label, size := OUTLINE_SIZE) -> void:
	label.add_theme_color_override("font_outline_color", COLOR_OUTLINE)
	label.add_theme_constant_override("outline_size", size)


## Kolor pozycji w menu: wybrana złota, zwykła biała, niedostępna szara.
static func paint_choice(label: Label, active: bool, usable := true) -> void:
	var color := COLOR_HIGHLIGHT if active else COLOR_TEXT
	label.add_theme_color_override("font_color", color if usable else COLOR_DISABLED)


## Pasek (HP, SP) w prostokącie `rect` wnętrza: ciemna ramka 1 px dookoła, puste tło, wypełnienie `part` (0–1).
static func draw_bar(item: CanvasItem, rect: Rect2, part: float, fill: Color, empty: Color) -> void:
	item.draw_rect(rect.grow(1), COLOR_OUTLINE)
	item.draw_rect(rect, empty)
	item.draw_rect(Rect2(rect.position, Vector2(bar_fill(rect.size.x, part), rect.size.y)), fill)


## Ile pikseli paska o szerokości `width` wypełnić dla części `part` (przycięte do 0–1, całe piksele).
static func bar_fill(width: float, part: float) -> int:
	return roundi(width * clampf(part, 0.0, 1.0))
