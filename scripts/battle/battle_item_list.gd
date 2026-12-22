class_name BattleItemList
extends Panel
## Lista przedmiotów do użycia obok kwiatu walki (płatek Przedmioty): nazwa z liczbą sztuk, pod listą
## działanie wskazanego albo powód, czemu nie można go teraz użyć. Tylko wyświetlanie; wejście
## przekazuje FlowerMenu, a zasady użycia są w ItemUse.

const MAX_ROWS := 5  ## tyle rodzajów widać naraz, reszta po przewinięciu (ListScroll)
const WIDTH := 180.0  ## mieści „Kamień do rzucania” z dwucyfrową liczbą sztuk
const LINE_HEIGHT := UiStyle.LINE_HEIGHT
const INFO_LINES := 2
const PADDING := Vector2(8, 4)
const CENTER := Vector2(100, 228)  ## środek listy (po lewej od kwiatu)
const BOTTOM_MARGIN := 4.0
const CURSOR := "> "
const NO_CURSOR := "  "

var _user: Battler
var _inventory: Inventory
var _items: Array[Item] = []
var _cursor := MenuCursor.new()
var _scroll := ListScroll.new(MAX_ROWS)
var _rows: Array[Label] = []
var _counts: Array[Label] = []
var _info: Label
var _more_up: Polygon2D
var _more_down: Polygon2D


func _init() -> void:
	add_theme_stylebox_override("panel", UiStyle.window_style())
	for i in MAX_ROWS:
		_rows.append(_label(i, HORIZONTAL_ALIGNMENT_LEFT, UiStyle.COLOR_INK))
		_counts.append(_label(i, HORIZONTAL_ALIGNMENT_RIGHT, UiStyle.COLOR_INK))
	_info = _label(0, HORIZONTAL_ALIGNMENT_LEFT, UiStyle.COLOR_INK_NARRATION)
	_info.size.y = INFO_LINES * LINE_HEIGHT
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_more_up = UiStyle.make_scroll_arrow(self, true)
	_more_down = UiStyle.make_scroll_arrow(self, false)
	hide()


## Napełnia listę rzeczami z `inventory` dla `user`, kursor na pierwszej.
func open(user: Battler, inventory: Inventory) -> void:
	_user = user
	_inventory = inventory
	_items = inventory.usable()
	_cursor.count = _items.size()
	_cursor.index = 0
	_scroll.top = 0
	_refresh()


func move(step: int) -> void:
	_cursor.move(step)
	_refresh()


## Wskazany przedmiot (lista otwiera się tylko, gdy coś w niej jest).
func current() -> Item:
	return _items[_cursor.index]


func _refresh() -> void:
	_scroll.follow(_cursor.index, _items.size())
	var count := _scroll.shown(_items.size())
	var rows_height := count * LINE_HEIGHT
	size = Vector2(WIDTH, rows_height + INFO_LINES * LINE_HEIGHT + PADDING.y * 2)
	var bottom_limit := get_viewport_rect().size.y - BOTTOM_MARGIN - size.y
	position = Vector2(CENTER.x - WIDTH / 2.0, minf(CENTER.y - size.y / 2.0, bottom_limit)).round()
	for i in MAX_ROWS:
		var shown := i < count
		_rows[i].visible = shown
		_counts[i].visible = shown
		if not shown:
			continue
		var index := _scroll.top + i
		var item := _items[index]
		var usable := ItemUse.can_use(item, _user)
		var active := index == _cursor.index
		_rows[i].text = (CURSOR if active else NO_CURSOR) + tr(item.display_name)
		UiStyle.paint_choice(_rows[i], active, usable)
		_counts[i].text = "×%d" % _inventory.count(item)
		UiStyle.paint_choice(_counts[i], false, usable)
	_info.position.y = PADDING.y + rows_height
	var selected := current()
	_info.text = selected.effect_text() if ItemUse.can_use(selected, _user) else tr("ITEM_HP_FULL")
	_more_up.visible = _scroll.more_above()
	_more_down.visible = _scroll.more_below(_items.size())
	_more_down.position.y = size.y


func _label(row: int, align: HorizontalAlignment, color: Color) -> Label:
	var label := UiStyle.make_label("", color)
	label.position = PADDING + Vector2(0, row * LINE_HEIGHT)
	label.size = Vector2(WIDTH - PADDING.x * 2, LINE_HEIGHT)
	label.horizontal_alignment = align
	add_child(label)
	return label
