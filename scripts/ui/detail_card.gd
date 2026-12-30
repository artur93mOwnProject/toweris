class_name DetailCard
extends Panel
## Karta jednej rzeczy (umiejętność, przedmiot): duża ikona i nazwa na wstążce w jej kolorze, niżej opis, który sam
## się przewija. Używana w kwiecie umiejętności i w oknie sklepu oraz nauczyciela. Tylko wyświetlanie.

const HEADER := 42.0
const ICON_SCALE := 2
const ICON_AT := Vector2(8, 6)
const TEXT_X := 48.0
const PADDING := Vector2(8, 6)
const TINT_FADE := 0.62  ## tyle papieru w kolorze wstążki

var _icon: Texture2D
var _tint := UiStyle.COLOR_BORDER
var _title: Label
var _subtitle: Label
var _body: ScrollText


func _init(rect: Rect2) -> void:
	add_theme_stylebox_override("panel", UiStyle.window_style())
	position = rect.position
	size = rect.size
	_title = _line(5.0, UiStyle.COLOR_INK)
	_subtitle = _line(21.0, UiStyle.COLOR_INK_NARRATION)
	_body = ScrollText.new(Rect2(PADDING.x, HEADER + PADDING.y, size.x - PADDING.x * 2, size.y - HEADER - PADDING.y * 2))
	add_child(_body)


## `icon` może być pusta (wolne miejsce w kwiecie): wtedy wstążka ma sam napis.
func show_entry(icon: Texture2D, title: String, subtitle: String, tint: Color, body: String) -> void:
	_icon = icon
	_tint = tint
	var x := TEXT_X if icon else PADDING.x
	for label: Label in [_title, _subtitle]:
		label.position.x = x
		label.size.x = size.x - x - 4.0
	_title.text = title
	_subtitle.text = subtitle
	_subtitle.add_theme_color_override("font_color", tint.darkened(0.45))
	_body.text = body
	queue_redraw()


## Środek ikony na ekranie (np. dla iskier po awansie).
func icon_center() -> Vector2:
	return global_position + ICON_AT + Vector2.ONE * 16.0


func _draw() -> void:
	var band := Rect2(Vector2.ONE * UiStyle.BORDER_WIDTH, Vector2(size.x - UiStyle.BORDER_WIDTH * 2, HEADER - UiStyle.BORDER_WIDTH))
	draw_rect(band, _tint.lerp(UiStyle.COLOR_WINDOW, TINT_FADE))
	draw_rect(Rect2(band.position, Vector2(band.size.x, 1)), _tint.lerp(Color.WHITE, 0.6))
	draw_rect(Rect2(band.position.x, band.end.y, band.size.x, 2), _tint.darkened(0.25))
	if _icon:
		var side := _icon.get_size() * ICON_SCALE
		var at := ICON_AT + ((Vector2.ONE * 32.0 - side) / 2.0).round()
		draw_texture_rect(_icon, Rect2(at, side), false)


func _line(y: float, color: Color) -> Label:
	var label := UiStyle.make_label("", color)
	label.position = Vector2(TEXT_X, y)
	label.size = Vector2(size.x - TEXT_X - 4.0, UiStyle.LINE_HEIGHT)
	label.clip_text = true
	add_child(label)
	return label
