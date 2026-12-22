class_name BagPage
extends MenuPage
## Zakładka Plecak: lista przedmiotów (te same w jednym wierszu z liczbą sztuk), opis wskazanego
## i złoto drużyny w rogu opisu.

const LIST := Rect2(12, 4, 220, 200)
const INFO := Rect2(240, 4, 212, 200)
const PADDING := Vector2(8, 8)
const LINE_HEIGHT := UiStyle.LINE_HEIGHT
const ICON_BOX := Vector2(14, 14)
const TEXT_X := 22.0
const BIG_ICON_SCALE := 3

var _inventory: Inventory
var _wallet: Wallet
var _items: Array[Item] = []
var _cursor := MenuCursor.new()
var _scroll: ListScroll

var _icons: Array[TextureRect] = []
var _rows: Array[Label] = []
var _arrow_up: Polygon2D
var _arrow_down: Polygon2D
var _big_icon: TextureRect
var _info: Label


func _init(inventory: Inventory, wallet: Wallet) -> void:
	_inventory = inventory
	_wallet = wallet


func _ready() -> void:
	_items = _inventory.unique()
	_cursor.count = _items.size()
	_build()
	_refresh()


func handle(event: InputEvent) -> bool:
	var step := MenuCursor.step_from(event)
	if step == 0:
		return false
	_cursor.move(step)
	_refresh()
	return true


func _refresh() -> void:
	_scroll.follow(_cursor.index, _items.size())
	for i in _rows.size():
		var shown := i < _scroll.shown(_items.size())
		_rows[i].visible = shown
		_icons[i].visible = shown
		if not shown:
			continue
		var index := _scroll.top + i
		var item := _items[index]
		var count := _inventory.count(item)
		_rows[i].text = tr(item.display_name) + ("  ×%d" % count if count > 1 else "")
		_icons[i].texture = item.icon
		UiStyle.paint_choice(_rows[i], index == _cursor.index)
	_arrow_up.visible = _scroll.more_above()
	_arrow_down.visible = _scroll.more_below(_items.size())
	_show_info()


func _show_info() -> void:
	if _items.is_empty():
		_big_icon.texture = null
		_info.text = tr("BAG_EMPTY")
		return
	var item := _items[_cursor.index]
	_big_icon.texture = item.icon
	if item.icon:
		_big_icon.size = item.icon.get_size() * BIG_ICON_SCALE
		_big_icon.position = Vector2(floorf((INFO.size.x - _big_icon.size.x) / 2.0), PADDING.y)
	var lines := PackedStringArray([tr(item.display_name)])
	if item.attack_bonus > 0:
		lines.append(tr("BAG_ATTACK_BONUS") % item.attack_bonus)
	if item.heal_amount > 0:
		lines.append(tr("ITEM_HEALS") % item.heal_amount)
	lines.append("")
	lines.append(tr(item.description))
	_info.text = "\n".join(lines)


func _build() -> void:
	var list := UiStyle.make_panel(LIST)
	add_child(list)
	_scroll = ListScroll.new(int((LIST.size.y - PADDING.y * 2) / LINE_HEIGHT))
	for i in _scroll.visible:
		var y := PADDING.y + i * LINE_HEIGHT
		var icon := _make_icon()
		icon.position = Vector2(PADDING.x, y)
		icon.size = ICON_BOX
		icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		list.add_child(icon)
		_icons.append(icon)
		var row := UiStyle.make_label("")
		row.position = Vector2(TEXT_X + PADDING.x, y)
		list.add_child(row)
		_rows.append(row)
	_arrow_up = UiStyle.make_scroll_arrow(list, true)
	_arrow_down = UiStyle.make_scroll_arrow(list, false)

	var info_panel := UiStyle.make_panel(INFO)
	add_child(info_panel)
	_big_icon = _make_icon()
	_big_icon.stretch_mode = TextureRect.STRETCH_SCALE
	info_panel.add_child(_big_icon)
	_info = UiStyle.make_label("", UiStyle.COLOR_INK_NARRATION)
	_info.position = Vector2(PADDING.x, 64)
	_info.size = Vector2(INFO.size.x - PADDING.x * 2, INFO.size.y - 72 - LINE_HEIGHT)
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_panel.add_child(_info)
	var gold := UiStyle.make_label(tr("BAG_GOLD") % _wallet.gold, UiStyle.COLOR_INK_HIGHLIGHT)
	gold.position = Vector2(PADDING.x, INFO.size.y - PADDING.y - LINE_HEIGHT)
	gold.size.x = INFO.size.x - PADDING.x * 2
	gold.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	info_panel.add_child(gold)


func _make_icon() -> TextureRect:
	var icon := TextureRect.new()
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	return icon
