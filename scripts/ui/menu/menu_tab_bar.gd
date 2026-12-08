class_name MenuTabBar
extends Control
## Pasek zakładek u góry menu: Q i E po bokach, nazwy zakładek, aktywna w ramce, pod spodem linia.

const TITLES: Array[String] = ["TAB_HERO", "TAB_FLOWER", "TAB_BAG", "TAB_MAP", "TAB_SYSTEM"]  ## jak MenuTabs.Tab
const SIDE := 32.0  ## miejsce na literę klawisza z każdej strony
const KEY_INSET := 10.0
const TOP := 4.0
const HEIGHT := 15.0

var _labels: Array[Label] = []
var _current := 0


func _init(width: float) -> void:
	size = Vector2(width, TOP + HEIGHT + 3.0)


func _ready() -> void:
	_add_key("Q", KEY_INSET)
	_add_key("E", size.x - KEY_INSET - 6.0)
	for i in TITLES.size():
		var label := UiStyle.make_label("")
		label.position = _tab_rect(i).position
		label.size.x = _tab_rect(i).size.x
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(label)
		_labels.append(label)


## Zaznacza zakładkę `tab`; napisy tłumaczy od nowa (po zmianie języka).
func show_current(tab: MenuTabs.Tab) -> void:
	_current = tab
	for i in _labels.size():
		_labels[i].text = tr(TITLES[i])
		UiStyle.paint_choice(_labels[i], i == tab)
	queue_redraw()


func _draw() -> void:
	draw_rect(_tab_rect(_current).grow_individual(-6, 0, -6, 0), UiStyle.COLOR_BORDER, false, 1.0)
	draw_rect(Rect2(8, size.y - 1, size.x - 16, 1), UiStyle.COLOR_BORDER)


func _tab_rect(index: int) -> Rect2:
	var width := floorf((size.x - SIDE * 2) / TITLES.size())
	return Rect2(SIDE + index * width, TOP, width, HEIGHT)


func _add_key(key: String, x: float) -> void:
	var label := UiStyle.make_label(key, UiStyle.COLOR_INK_DISABLED)
	label.position = Vector2(x, TOP)
	add_child(label)
