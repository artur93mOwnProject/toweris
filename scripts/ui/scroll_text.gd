class_name ScrollText
extends Control
## Opis w stałym prostokącie, który nigdy z niego nie wychodzi: tekst się zawija, a gdy jest za długi,
## sam się powoli przewija (AutoScroll). Strzałki po prawej mówią, że jest coś wyżej albo niżej.
## Widać zawsze pełne wiersze. Nowy tekst zaczyna się od góry, ten sam nie przerywa przewijania.

const LINE_HEIGHT := UiStyle.LINE_HEIGHT

var text: String:
	set(value):
		if value == text:
			return
		text = value
		_time = 0.0
		_fit()

var _time := 0.0
var _window: Control
var _label: Label
var _more_up: Polygon2D
var _more_down: Polygon2D


func _init(rect: Rect2, color := UiStyle.COLOR_INK) -> void:
	_window = Control.new()
	_window.clip_contents = true
	add_child(_window)
	_label = UiStyle.make_label("", color)
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_constant_override("line_spacing", 0)
	_window.add_child(_label)
	_more_up = UiStyle.make_scroll_arrow(self, true)
	_more_down = UiStyle.make_scroll_arrow(self, false)
	place(rect)


## Zmienia miejsce i rozmiar opisu (np. pod listą o innej liczbie wierszy).
func place(rect: Rect2) -> void:
	position = rect.position
	if size == rect.size and _window.size.x > 0.0:
		return
	size = rect.size
	_window.size = Vector2(rect.size.x, visible_height(rect.size.y))
	_more_up.position = Vector2(size.x, 0)
	_more_down.position = Vector2(size.x, _window.size.y)
	_time = 0.0
	_fit()


## Wysokość pełnych wierszy, które mieszczą się w `height` (co najmniej jeden).
static func visible_height(height: float) -> float:
	return maxf(floorf(height / LINE_HEIGHT), 1.0) * LINE_HEIGHT


## Ile pikseli tekstu nie mieści się w okienku (0 = widać cały).
func overflow() -> float:
	return maxf(_label.size.y - _window.size.y, 0.0)


func _process(delta: float) -> void:
	if overflow() <= 0.0 or not is_visible_in_tree():
		return
	_time += delta
	_scroll()


func _fit() -> void:
	_label.text = ""  # stary, dłuższy tekst rozepchnąłby Label przed policzeniem wysokości
	_label.size = Vector2(_window.size.x, 0)
	_label.text = text
	_label.size = Vector2(_window.size.x, ceilf(_label.get_minimum_size().y))
	_scroll()


func _scroll() -> void:
	var offset := AutoScroll.offset_at(_time, overflow())
	_label.position.y = -offset
	_more_up.visible = offset > 0
	_more_down.visible = offset < floori(overflow())
