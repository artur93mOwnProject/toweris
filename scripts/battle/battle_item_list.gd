class_name BattleItemList
extends Panel
## Lista przedmiotów do użycia obok kwiatu walki (płatek Przedmioty): nazwa z liczbą sztuk, pod listą
## działanie wskazanego albo powód, czemu nie można go teraz użyć. Tylko wyświetlanie; wejście
## przekazuje FlowerMenu, a zasady użycia są w ItemUse.

const MAX_ROWS := 5  ## tyle rodzajów widać naraz, reszta po przewinięciu (ListScroll)
const WIDTH := 196.0  ## mieści „Kamień do rzucania” z dwucyfrową liczbą sztuk
const ROW_HEIGHT := IconList.ROW_HEIGHT
const LINE_HEIGHT := UiStyle.LINE_HEIGHT
const INFO_LINES := 2
const PADDING := Vector2(8, 4)
const CENTER := Vector2(100, 217)  ## środek listy (po lewej od kwiatu)
const BOTTOM_MARGIN := 4.0

var _user: Battler
var _inventory: Inventory
var _items: Array[Item] = []
var _cursor := MenuCursor.new()
var _list: IconList
var _info: ScrollText


func _init() -> void:
	add_theme_stylebox_override("panel", UiStyle.window_style())
	_list = IconList.new(Vector2(2, PADDING.y), WIDTH - 4.0, MAX_ROWS)
	add_child(_list)
	_info = ScrollText.new(Rect2(PADDING, Vector2(WIDTH - PADDING.x * 2, INFO_LINES * LINE_HEIGHT)),
			UiStyle.COLOR_INK_NARRATION)
	add_child(_info)
	hide()


## Napełnia listę rzeczami z `inventory` dla `user`, kursor na pierwszej.
func open(user: Battler, inventory: Inventory) -> void:
	_user = user
	_inventory = inventory
	_items = inventory.usable()
	_cursor.count = _items.size()
	_cursor.index = 0
	_refresh()


func move(step: int) -> void:
	_cursor.move(step)
	_refresh()


## Wskazany przedmiot (lista otwiera się tylko, gdy coś w niej jest).
func current() -> Item:
	return _items[_cursor.index]


func _refresh() -> void:
	var rows_height := mini(_items.size(), MAX_ROWS) * ROW_HEIGHT
	size = Vector2(WIDTH, rows_height + INFO_LINES * LINE_HEIGHT + PADDING.y * 2)
	var bottom_limit := get_viewport_rect().size.y - BOTTOM_MARGIN - size.y
	position = Vector2(CENTER.x - WIDTH / 2.0, minf(CENTER.y - size.y / 2.0, bottom_limit)).round()
	var entries: Array[IconList.Entry] = []
	for item in _items:
		entries.append(IconList.Entry.new(ItemLook.tile(item), tr(item.display_name), "×%d" % _inventory.count(item), ItemUse.can_use(item, _user)))
	_list.show_entries(entries, _cursor.index)
	_info.position.y = PADDING.y + rows_height
	var selected := current()
	_info.text = selected.effect_text() if ItemUse.can_use(selected, _user) else tr("ITEM_HP_FULL")
