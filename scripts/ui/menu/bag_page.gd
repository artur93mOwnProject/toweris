class_name BagPage
extends MenuPage
## Zakładka Plecak: lista przedmiotów z ikonami (te same w jednym wierszu z liczbą sztuk), karta wskazanego
## i złoto drużyny pod kartą. Kolory kafelków daje ItemLook.

const LIST := Rect2(10, 4, 232, 200)
const ROWS := 9
const CARD := Rect2(250, 4, 204, 170)
const GOLD := Rect2(250, 180, 204, 24)
const GOLD_TINT := ItemLook.STORY

var _inventory: Inventory
var _wallet: Wallet
var _items: Array[Item] = []
var _cursor := MenuCursor.new()
var _list: IconList
var _card: DetailCard


func _init(inventory: Inventory, wallet: Wallet) -> void:
	_inventory = inventory
	_wallet = wallet


func _ready() -> void:
	_items = _inventory.unique()
	_cursor.count = _items.size()
	add_child(StripedPanel.new(LIST, ROWS, IconList.ROW_HEIGHT))
	_list = IconList.new(LIST.position + Vector2.ONE, LIST.size.x - 2.0, ROWS)
	add_child(_list)
	_card = DetailCard.new(CARD)
	add_child(_card)
	var purse := DetailCard.new(GOLD, DetailCard.Layout.SLIM)
	purse.show_entry(null, tr("BAG_GOLD") % _wallet.gold, "", GOLD_TINT, "")
	add_child(purse)
	_refresh()


func handle(event: InputEvent) -> bool:
	var step := MenuCursor.step_from(event)
	if step == 0 or _items.is_empty():
		return false
	_cursor.move(step)
	_refresh()
	return true


func _refresh() -> void:
	var entries: Array[IconList.Entry] = []
	for item in _items:
		var count := _inventory.count(item)
		entries.append(IconList.Entry.new(ItemLook.tile(item), tr(item.display_name), "×%d" % count if count > 1 else ""))
	_list.show_entries(entries, _cursor.index)
	if _items.is_empty():
		_card.show_entry(null, tr("BAG_EMPTY"), "", UiStyle.COLOR_BORDER, "")
		return
	var shown := _items[_cursor.index]
	var lines := PackedStringArray()
	if not shown.effect_text().is_empty():
		lines.append(shown.effect_text())
	lines.append(tr(shown.description))
	_card.show_entry(ItemLook.tile(shown), tr(shown.display_name), tr(ItemLook.kind_key(shown)), ItemLook.tint(shown), "\n".join(lines))
