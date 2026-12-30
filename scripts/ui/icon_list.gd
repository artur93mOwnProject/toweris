class_name IconList
extends Control
## Lista z ikonami, wspólna dla menu, sklepu i okienka wyboru: ikona na kafelku, nazwa, wartość po prawej,
## podświetlony wiersz i strzałki, gdy lista jest dłuższa niż okno (ListScroll). Tylko wyświetlanie.

const ROW_HEIGHT := 22.0
const ICON_X := 6.0
const ICON_SIDE := 18.0
const TEXT_X := 30.0
const VALUE_INSET := 8.0


## Jeden wiersz listy.
class Entry:
	var icon: Texture2D
	var text: String
	var value: String
	var usable: bool

	func _init(entry_icon: Texture2D, entry_text: String, entry_value := "", can_use := true) -> void:
		icon = entry_icon
		text = entry_text
		value = entry_value
		usable = can_use


var _scroll: ListScroll
var _highlight: Panel
var _icons: Array[TextureRect] = []
var _texts: Array[Label] = []
var _values: Array[Label] = []
var _more_up: Polygon2D
var _more_down: Polygon2D


func _init(at: Vector2, width: float, rows: int) -> void:
	position = at
	size = Vector2(width, rows * ROW_HEIGHT)
	_scroll = ListScroll.new(rows)
	_highlight = UiStyle.make_row_highlight(width - 2.0)
	_highlight.size.y = ROW_HEIGHT - 1.0
	add_child(_highlight)
	for i in rows:
		var y := i * ROW_HEIGHT
		var icon := TextureRect.new()
		icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		icon.position = Vector2(ICON_X, y + 2.0)
		icon.size = Vector2.ONE * ICON_SIDE
		add_child(icon)
		_icons.append(icon)
		_texts.append(_label(y, HORIZONTAL_ALIGNMENT_LEFT))
		_values.append(_label(y, HORIZONTAL_ALIGNMENT_RIGHT))
	_more_up = UiStyle.make_scroll_arrow(self, true)
	_more_down = UiStyle.make_scroll_arrow(self, false)


func show_entries(entries: Array[Entry], current: int) -> void:
	_scroll.follow(current, entries.size())
	_highlight.visible = not entries.is_empty()
	_more_up.visible = _scroll.more_above()
	_more_down.visible = _scroll.more_below(entries.size())
	for i in _texts.size():
		var shown := i < _scroll.shown(entries.size())
		for part: Control in [_icons[i], _texts[i], _values[i]]:
			part.visible = shown
		if not shown:
			continue
		var index := _scroll.top + i
		var entry := entries[index]
		var active := index == current
		if active:
			_highlight.position = Vector2(1, i * ROW_HEIGHT)
		_icons[i].texture = entry.icon
		_texts[i].text = entry.text
		UiStyle.paint_choice(_texts[i], active, entry.usable or active)
		_values[i].text = entry.value
		UiStyle.paint_choice(_values[i], false, entry.usable)


func _label(y: float, align: HorizontalAlignment) -> Label:
	var label := UiStyle.make_label("")
	label.position = Vector2(TEXT_X, y + 1.0)
	label.size = Vector2(size.x - TEXT_X - VALUE_INSET, UiStyle.LINE_HEIGHT)
	label.horizontal_alignment = align
	add_child(label)
	return label
