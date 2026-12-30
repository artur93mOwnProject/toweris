class_name UiStyle
extends RefCounted
## Wspólny wygląd okienek gry (walka, dialogi, później menu i sklep): kolory, czcionka, panele.
## Styl „Zielnik”: kremowy papier w ramce z łodyżki; duże okna mają pąki w rogach (grafika 9-slice),
## małe tylko cienką zieloną ramkę. Tekst na papierze ciemnobrązowy (COLOR_INK…), napisy na mapie
## i obrazach białe z ciemnym obrysem (COLOR_TEXT…). Zmiana tutaj zmienia wszystkie okienka.

## Czcionka m6x11plus (data/ui/theme.tres, domyślny motyw projektu): siatka 18, więc rozmiar tylko
## 18 albo 36 (1 albo 2 piksele ekranu na piksel czcionki), inaczej litery się rozmazują.
const FONT := preload("res://assets/fonts/m6x11plus.ttf")
const FONT_SIZE := 18
const TITLE_FONT_SIZE := FONT_SIZE * 2
const LINE_HEIGHT := 18.0  ## wysokość linii tekstu (z miejscem na ogonki i kreski nad wielkimi literami)
const OUTLINE_SIZE := 4
const BORDER_WIDTH := 2
const CORNER_RADIUS := 2
const FRAME := preload("res://assets/ui/window/frame.png")
const FRAME_SLICE := 24  ## 9-slice ramki: rogi z pąkami (piksele tekstury)
const FRAME_OVERHANG := 11  ## łodyżka i pąki wystają tyle pikseli poza prostokąt okna (papier = prostokąt)

const SCROLL_ARROW := [Vector2(-3, 2), Vector2(4, 2), Vector2(0.5, -2)]  ## trójkąt w górę, środkiem na brzegu okienka

const COLOR_WINDOW := Color("f1e3bf")  # papier
const COLOR_BORDER := Color("164c2d")  # łodyżka
const COLOR_ROW := Color("e4cd96")  # podświetlony wiersz listy
const COLOR_INK := Color("3d2b1f")  # tekst na papierze
const COLOR_INK_HIGHLIGHT := Color("b8361e")  # aktywny wybór na papierze, imię mówcy
const COLOR_INK_DISABLED := Color("a89478")
const COLOR_INK_NARRATION := Color("6e5b49")
const COLOR_INK_BETTER := Color("2f7a4a")  # podgląd ekwipunku: statystyka rośnie
const COLOR_INK_WORSE := COLOR_INK_HIGHLIGHT  # statystyka spada
const COLOR_TEXT := Color.WHITE  # napisy na mapie i obrazach (z obrysem)
const COLOR_HIGHLIGHT := Color("ffe066")  # aktywny wybór, imię mówcy
const COLOR_DISABLED := Color("9aa0b5")  # np. bohater bez przytomności
const COLOR_NARRATION := Color("d8e2ff")  # tekst narratora
const COLOR_OUTLINE := Color("101830")  # obrys liczb, ciemne tło pod okienkami
const COLOR_BAR_EMPTY := Color("3a2030")  # puste tło pasków HP i SP
const COLOR_BAR_HP := Color("6cd05a")
const COLOR_BAR_HP_LOW := Color("e8504a")
const COLOR_BAR_SP := Color("5aa8f0")
const PULSE_TIME := 0.9  ## ramka wyboru
const BAR_LOW_HP := 0.3  ## poniżej tej części HP pasek robi się czerwony


## Tło okienka: papier z cienką ramką z łodyżki, a z `framed` pełna ramka z pąkami w rogach (dla dużych
## okien: dialog, ekwipunek; wystaje FRAME_OVERHANG pikseli poza okno, więc okno potrzebuje miejsca dookoła).
static func window_style(framed := false) -> StyleBox:
	if framed:
		var frame := StyleBoxTexture.new()
		frame.texture = FRAME
		frame.set_texture_margin_all(FRAME_SLICE)
		frame.set_expand_margin_all(FRAME_OVERHANG)
		frame.set_content_margin_all(0)
		frame.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		frame.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		return frame
	var style := StyleBoxFlat.new()
	style.bg_color = COLOR_WINDOW
	style.border_color = COLOR_BORDER
	style.set_border_width_all(BORDER_WIDTH)
	style.set_corner_radius_all(CORNER_RADIUS)
	return style


## Okienko w podanym prostokącie (jeszcze bez rodzica); `framed` jak w window_style().
static func make_panel(rect: Rect2, framed := false) -> Panel:
	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel", window_style(framed))
	panel.position = rect.position
	panel.size = rect.size
	return panel


## Sama zielona obwódka na zewnątrz obrazka `content` (mapa): obrazek jej nie zasłania.
static func make_border(content: Rect2) -> Panel:
	return make_panel(content.grow(BORDER_WIDTH))


## Napis w okienku (domyślnie ciemny tekst na papierze; napisy na mapie podają COLOR_TEXT i obrys).
static func make_label(text: String, color := COLOR_INK) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", FONT_SIZE)
	label.add_theme_color_override("font_color", color)
	return label


## Ciemny obrys liter: tekst czytelny na obrazie (intro, liczby obrażeń).
static func add_outline(label: Label, size := OUTLINE_SIZE) -> void:
	label.add_theme_color_override("font_outline_color", COLOR_OUTLINE)
	label.add_theme_constant_override("outline_size", size)


## Kolor pozycji w menu na papierze: wybrana czerwona jak pąk, zwykła ciemna, niedostępna wyblakła.
static func paint_choice(label: Label, active: bool, usable := true) -> void:
	var color := COLOR_INK_HIGHLIGHT if active else COLOR_INK
	label.add_theme_color_override("font_color", color if usable else COLOR_INK_DISABLED)


## Podświetlenie wybranego wiersza listy: ciemniejszy papier z czerwoną kreską z lewej, szeroki na `width`.
static func make_row_highlight(width: float) -> Panel:
	var style := StyleBoxFlat.new()
	style.bg_color = COLOR_ROW
	style.border_color = COLOR_INK_HIGHLIGHT
	style.border_width_left = 2
	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel", style)
	panel.size = Vector2(width, LINE_HEIGHT)
	return panel


## Puste gniazdo na rzecz albo umiejętność: zagłębienie w kolorze `color`.
static func draw_socket(item: CanvasItem, rect: Rect2, color: Color) -> void:
	item.draw_rect(rect, color.darkened(0.55))
	item.draw_rect(rect.grow(-1), color.lerp(COLOR_WINDOW, 0.7))
	item.draw_rect(Rect2(rect.position + Vector2.ONE, Vector2(rect.size.x - 2, 2)), color.lerp(COLOR_WINDOW, 0.35))


## Złota ramka wybranego miejsca; rośnie i maleje o piksel, więc trzeba ją rysować co klatkę.
static func draw_selection(item: CanvasItem, rect: Rect2) -> void:
	var grown := rect.grow((1 if fmod(Time.get_ticks_msec() / 1000.0, PULSE_TIME) < PULSE_TIME / 2.0 else 2) + 0.5)
	item.draw_rect(grown, COLOR_OUTLINE, false, 3.0)
	item.draw_rect(grown, COLOR_HIGHLIGHT, false, 1.0)


## Pasek (HP, SP) w prostokącie `rect` wnętrza: ciemna ramka 1 px dookoła, puste tło, wypełnienie `part` (0–1).
static func draw_bar(item: CanvasItem, rect: Rect2, part: float, fill: Color, empty: Color) -> void:
	item.draw_rect(rect.grow(1), COLOR_OUTLINE)
	item.draw_rect(rect, empty)
	item.draw_rect(Rect2(rect.position, Vector2(bar_fill(rect.size.x, part), rect.size.y)), fill)


## Kolor paska HP wypełnionego w części `part`: czerwony, gdy zostało mało.
static func hp_bar_color(part: float) -> Color:
	return COLOR_BAR_HP_LOW if part < BAR_LOW_HP else COLOR_BAR_HP


## Znak z pikseli `shape` (lewy górny róg w `origin`) z ciemnym obrysem: znaczniki zadań i mapa.
static func draw_icon(item: CanvasItem, shape: Array[Vector2i], origin: Vector2, color: Color) -> void:
	for pixel in QuestMarkerArt.outline(shape):
		item.draw_rect(Rect2(origin + Vector2(pixel), Vector2.ONE), COLOR_OUTLINE)
	for pixel in shape:
		item.draw_rect(Rect2(origin + Vector2(pixel), Vector2.ONE), color)


## Ile pikseli paska o szerokości `width` wypełnić dla części `part` (przycięte do 0–1, całe piksele).
static func bar_fill(width: float, part: float) -> int:
	return roundi(width * clampf(part, 0.0, 1.0))


## Strzałka „jest więcej” na środku górnego (`up`) albo dolnego brzegu okienka `panel` listy.
## Dolną trzeba przesunąć, gdy okienko zmienia wysokość (position.y = wysokość).
static func make_scroll_arrow(panel: Control, up: bool) -> Polygon2D:
	var arrow := Polygon2D.new()
	var points := PackedVector2Array()
	for p: Vector2 in SCROLL_ARROW:
		points.append(Vector2(p.x, p.y if up else -p.y))
	arrow.polygon = points
	arrow.color = COLOR_INK_HIGHLIGHT
	arrow.position = Vector2(panel.size.x / 2.0, 0.0 if up else panel.size.y)
	panel.add_child(arrow)
	return arrow
