class_name MenuTabBar
extends Control
## Pasek zakładek u góry menu i sklepu: Q i E po bokach, zakładki jak wstążki z książki zwisające z górnej krawędzi
## papieru. Nieaktywne są krótkie i wyblakłe, aktywna zjeżdża niżej w pełnym kolorze, a po niej co chwilę
## przelatuje błysk (ruch o całe piksele).

const TITLES: Array[String] = ["TAB_HERO", "TAB_EQUIPMENT", "TAB_FLOWER", "TAB_BAG", "TAB_MAP", "TAB_SYSTEM"]  ## jak MenuTabs.Tab
const COLORS: Array[Color] = [Color("b8361e"), Color("6a4a8a"), Color("c98a1a"), Color("7a4a2a"), Color("2f7a4a"), Color("3d5a8a")]
const SIDE := 28.0  ## miejsce na literę klawisza z każdej strony
const KEY_INSET := 17.0  ## litery obok listków ramki, nie na nich
const KEY_TOP := 2.0
const MAX_GAP := 16.0  ## przy krótkich napisach wstążki nie rozjeżdżają się dalej
const RIBBON_PAD := 7.0  ## wstążka szersza od napisu o tyle z każdej strony
const SHORT := 17.0  ## długość nieaktywnej wstążki
const LONG := 22.0  ## długość aktywnej
const NOTCH := 4.0  ## głębokość wcięcia „jaskółczego ogona” na dole wstążki
const FADE := 0.55  ## nieaktywna wstążka: tyle koloru ustępuje papierowi
const DROP_TIME := 0.12  ## zjazd aktywnej wstążki (sekundy)
const GLINT_PERIOD := 2.4  ## co ile sekund przelatuje błysk
const GLINT_TIME := 0.45  ## jak długo leci
const GLINT_COLOR := Color(1, 1, 0.85, 0.45)

var _titles: Array[String]
var _colors: Array[Color]
var _labels: Array[Label] = []
var _widths: Array[float] = []
var _lefts: Array[float] = []
var _current := 0
var _drop := 1.0  ## 0..1: jak daleko zjechała aktywna wstążka
var _clock := 0.0
var _keys: Dictionary[Label, String] = {}  # napis z klawiszem -> jego znacznik (ControlNames)


## Bez `titles` i `colors` to zakładki głównego menu; sklep podaje swoje półki.
func _init(width: float, titles: Array[String] = TITLES, colors: Array[Color] = COLORS) -> void:
	_titles = titles
	_colors = colors
	size = Vector2(width, LONG + 2.0)


func _ready() -> void:
	Controls.device_changed.connect(_refresh_keys)
	_add_key("{tab_prev}", KEY_INSET)
	_add_key("{tab_next}", size.x - KEY_INSET - 6.0)
	for i in _titles.size():
		var label := UiStyle.make_label("")
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(label)
		_labels.append(label)
	_measure()


## Zaznacza zakładkę `tab`; napisy tłumaczy od nowa (po zmianie języka).
func show_current(tab: int) -> void:
	if tab != _current:
		_drop = 0.0
		_clock = 0.0
	_current = tab
	_measure()
	_layout()


func _measure() -> void:
	var titles: Array[String] = []
	for i in _labels.size():
		_labels[i].text = tr(_titles[i])
		titles.append(_labels[i].text)
	_widths = ribbon_widths(titles)
	_lefts = ribbon_lefts(_widths, size.x)


func _process(delta: float) -> void:
	_clock = fmod(_clock + delta, GLINT_PERIOD)
	_drop = minf(_drop + delta / DROP_TIME, 1.0)
	_layout()


func _layout() -> void:
	for i in _labels.size():
		var rect := _ribbon(i)
		var label := _labels[i]
		label.position = Vector2(rect.position.x, rect.end.y - NOTCH - UiStyle.LINE_HEIGHT + 2.0)
		label.size.x = rect.size.x
		var color := UiStyle.COLOR_WINDOW if i == _current else UiStyle.COLOR_INK
		label.add_theme_color_override("font_color", color)
	queue_redraw()


func _draw() -> void:
	for i in _titles.size():
		var rect := _ribbon(i)
		var color: Color = _colors[i] if i == _current else _colors[i].lerp(UiStyle.COLOR_WINDOW, FADE)
		var points := _ribbon_points(rect)
		draw_colored_polygon(points, color)
		points.append(points[0])
		draw_polyline(points, color.darkened(0.35), 1.0)
		if i == _current:
			_draw_glint(rect)


## Prostokąt wstążki (od górnej krawędzi papieru w dół) dopasowany do szerokości napisu.
func _ribbon(index: int) -> Rect2:
	var length := SHORT
	if index == _current:
		length = roundf(lerpf(SHORT, LONG, _drop))
	return Rect2(_lefts[index], 0, _widths[index], length)


## Szerokości wstążek z napisami w bieżącym języku.
static func ribbon_widths(titles: Array[String]) -> Array[float]:
	var widths: Array[float] = []
	for title in titles:
		widths.append(ceilf(UiStyle.FONT.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.FONT_SIZE).x) + RIBBON_PAD * 2)
	return widths


## Lewe brzegi wstążek na pasku szerokości `total`: między wszystkimi jest ten sam odstęp (całe piksele),
## bez względu na długość napisów, a cały rząd stoi na środku.
static func ribbon_lefts(widths: Array[float], total: float) -> Array[float]:
	var sum := 0.0
	for width in widths:
		sum += width
	var free := total - SIDE * 2 - sum
	var gap := clampf(floorf(free / (widths.size() + 1)), 0.0, MAX_GAP)
	var x := floorf((total - sum - gap * (widths.size() - 1)) / 2.0)
	var lefts: Array[float] = []
	for width in widths:
		lefts.append(x)
		x += width + gap
	return lefts


## Obrys wstążki z wcięciem na dole (jaskółczy ogon).
func _ribbon_points(rect: Rect2) -> PackedVector2Array:
	var mid := rect.position.x + floorf(rect.size.x / 2.0)
	return PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end,
			Vector2(mid, rect.end.y - NOTCH), Vector2(rect.position.x, rect.end.y)])


## Ukośny pasek światła (2 px) przesuwany o całe piksele przez wstążkę, potem przerwa do następnego.
func _draw_glint(rect: Rect2) -> void:
	if _clock > GLINT_TIME:
		return
	var travel := rect.size.x + rect.size.y
	var front := rect.position.x - rect.size.y + floorf(_clock / GLINT_TIME * travel)
	for y in int(rect.size.y - NOTCH):
		var x := front + y / 2
		for dx in 2:
			var px := x + dx
			if px > rect.position.x and px < rect.end.x - 1:
				draw_rect(Rect2(px, rect.position.y + y, 1, 1), GLINT_COLOR)


## Gracz przeszedł z klawiatury na pada albo z powrotem.
func _refresh_keys() -> void:
	for label: Label in _keys:
		label.text = ControlNames.fill(_keys[label])


func _add_key(key: String, x: float) -> void:
	var label := UiStyle.make_label(ControlNames.fill(key), UiStyle.COLOR_INK_NARRATION)
	_keys[label] = key
	label.position = Vector2(x, KEY_TOP)
	add_child(label)
