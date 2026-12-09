class_name MessageBox
extends Panel
## Okienko z jednym komunikatem u góry ekranu (walka: „Hero attacks!”, opis umiejętności w kwiecie).
## Szerokość rośnie z tekstem, okienko zostaje wyśrodkowane; tekst dłuższy niż ekran zawija się
## w kolejne linie, a okienko rośnie w dół. Tekst nigdy nie dotyka ramki.

const TOP := 30.0  ## górna krawędź okienka (piksele ekranu)
const MIN_WIDTH := 280.0  ## krótkie komunikaty mają stałą szerokość, żeby okienko nie skakało
const MIN_HEIGHT := UiStyle.LINE_HEIGHT + 4.0
const PADDING := Vector2(8, 2)  ## odstęp tekstu od krawędzi okienka
const SCREEN_MARGIN := 10.0  ## okienko nie podchodzi bliżej krawędzi ekranu

var _label: Label


func _init() -> void:
	add_theme_stylebox_override("panel", UiStyle.window_style())
	_label = UiStyle.make_label("")
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_label)
	_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_label.offset_left = PADDING.x
	_label.offset_top = PADDING.y
	_label.offset_right = -PADDING.x
	_label.offset_bottom = -PADDING.y
	hide()


## Pokazuje `text`, dopasowując okienko do jego długości.
func show_text(text: String) -> void:
	_label.text = ""  # stary tekst w nowym, węższym okienku też rozepchnąłby Label
	var screen := get_viewport_rect().size.x
	var font := _label.get_theme_font("font")
	var line := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.FONT_SIZE).x
	var width := fit_width(line, screen - SCREEN_MARGIN * 2)
	size = Vector2(width, MIN_HEIGHT)
	position = Vector2(roundf((screen - width) / 2.0), TOP)
	# Tekst dopiero po ustawieniu szerokości: zawijany Label bez szerokości łamie tekst na litery i rośnie w dół.
	# Wysokość z Labela, który już zna szerokość i liczbę linii.
	_label.text = text
	size.y = maxf(MIN_HEIGHT, ceilf(_label.get_minimum_size().y) + PADDING.y * 2)
	show()


## Szerokość okienka dla tekstu o szerokości `text_width` (jedna linia): tekst z marginesami,
## nie mniej niż MIN_WIDTH i nie więcej niż `max_width` (wtedy tekst się zawija). Całe piksele.
static func fit_width(text_width: float, max_width: float) -> float:
	return clampf(ceilf(text_width) + PADDING.x * 2, MIN_WIDTH, floorf(max_width))
