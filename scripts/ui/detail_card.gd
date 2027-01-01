class_name DetailCard
extends Panel
## Karta jednej rzeczy (umiejętność, przedmiot, ustawienie): ikona i nazwa na wstążce w jej kolorze, a obok albo
## niżej opis, który sam się przewija. Używana we wszystkich zakładkach menu i w sklepie. Tylko wyświetlanie.
## FULL = duża ikona i dwa wiersze na wstążce, SLIM = sam tytuł na wąskiej wstążce, SIDE = niska karta z ikoną z lewej.

enum Layout { FULL, SLIM, SIDE }

const HEADERS := {Layout.FULL: 42.0, Layout.SLIM: 22.0, Layout.SIDE: 0.0}
const SIDE_COLUMN := 46.0  ## szerokość wstążki z ikoną w układzie SIDE
const ICON_BOX := Rect2(8, 6, 32, 32)
const ICON_SCALE := 2
const TEXT_X := 48.0
const PADDING := Vector2(8, 6)
const TINT_FADE := 0.62  ## tyle papieru w kolorze wstążki

var _layout: Layout
var _icon: Texture2D
var _tint := UiStyle.COLOR_BORDER
var _title: Label
var _subtitle: Label
var _body: ScrollText


func _init(rect: Rect2, layout := Layout.FULL) -> void:
	add_theme_stylebox_override("panel", UiStyle.window_style())
	_layout = layout
	position = rect.position
	size = rect.size
	_title = _line(5.0 if layout == Layout.FULL else 2.0, UiStyle.COLOR_INK)
	_subtitle = _line(21.0, UiStyle.COLOR_INK_NARRATION)
	_subtitle.visible = layout == Layout.FULL
	var area := Rect2(PADDING.x, HEADERS[layout] + PADDING.y, size.x - PADDING.x * 2, size.y - HEADERS[layout] - PADDING.y * 2)
	if layout == Layout.SIDE:
		var x := SIDE_COLUMN + PADDING.x
		area = Rect2(x, UiStyle.LINE_HEIGHT + 1.0, size.x - x - PADDING.x, size.y - UiStyle.LINE_HEIGHT - 3.0)
	_body = ScrollText.new(area)
	add_child(_body)


## `icon` może być pusta (np. wolne miejsce w kwiecie): wtedy wstążka ma sam napis.
func show_entry(icon: Texture2D, title: String, subtitle: String, tint: Color, body: String) -> void:
	_icon = icon
	_tint = tint
	var x := TEXT_X if icon and _layout == Layout.FULL else PADDING.x
	if _layout == Layout.SIDE:
		x = SIDE_COLUMN + PADDING.x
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
	return global_position + ICON_BOX.get_center()


func _draw() -> void:
	var edge := float(UiStyle.BORDER_WIDTH)
	var ribbon := _tint.lerp(UiStyle.COLOR_WINDOW, TINT_FADE)
	if _layout == Layout.SIDE:
		draw_rect(Rect2(edge, edge, SIDE_COLUMN - edge, size.y - edge * 2), ribbon)
		draw_rect(Rect2(SIDE_COLUMN, edge, 2, size.y - edge * 2), _tint.darkened(0.25))
	else:
		var header: float = HEADERS[_layout]
		draw_rect(Rect2(edge, edge, size.x - edge * 2, header - edge), ribbon)
		draw_rect(Rect2(edge, edge, size.x - edge * 2, 1), _tint.lerp(Color.WHITE, 0.6))
		draw_rect(Rect2(edge, header, size.x - edge * 2, 2), _tint.darkened(0.25))
	if _icon:
		var side := _icon.get_size() * ICON_SCALE
		var center := ICON_BOX.get_center()
		if _layout == Layout.SIDE:
			center = Vector2(SIDE_COLUMN / 2.0 + 1.0, size.y / 2.0)
		draw_texture_rect(_icon, Rect2((center - side / 2.0).round(), side), false)


func _line(y: float, color: Color) -> Label:
	var label := UiStyle.make_label("", color)
	label.position = Vector2(TEXT_X, y)
	label.size = Vector2(size.x - TEXT_X - 4.0, UiStyle.LINE_HEIGHT)
	label.clip_text = true
	add_child(label)
	return label
