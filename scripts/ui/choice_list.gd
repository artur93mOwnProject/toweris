class_name ChoiceList
extends Panel
## Papierowe okienko z odpowiedziami do wyboru w rozmowie; kursor to MenuCursor.

const PADDING := Vector2(12, 4)
const MARK := "> "
const NO_MARK := "   "

var _cursor := MenuCursor.new()
var _texts: PackedStringArray
var _labels: Array[Label] = []


func _init(texts: PackedStringArray) -> void:
	_texts = texts
	_cursor.count = texts.size()
	add_theme_stylebox_override("panel", UiStyle.window_style())
	var width := 0.0
	for i in texts.size():
		var label := UiStyle.make_label(MARK + texts[i])
		label.position = PADDING + Vector2(0, UiStyle.LINE_HEIGHT * i)
		add_child(label)
		_labels.append(label)
		width = maxf(width, UiStyle.FONT.get_string_size(MARK + texts[i], HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.FONT_SIZE).x)
	size = Vector2(ceilf(width), UiStyle.LINE_HEIGHT * texts.size()) + PADDING * 2.0
	_paint()


func index() -> int:
	return _cursor.index


func move(step: int) -> void:
	_cursor.move(step)
	_paint()


func _paint() -> void:
	for i in _labels.size():
		var active := i == _cursor.index
		_labels[i].text = (MARK if active else NO_MARK) + _texts[i]
		UiStyle.paint_choice(_labels[i], active)
