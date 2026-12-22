class_name ItemOffer
extends Offer
## Przedmiot na sprzedaż. Rzeczy do założenia są po jednej: kto już ją ma (w plecaku albo na sobie),
## drugiej nie kupi. Mikstury i kamienie można brać bez końca.

const OWNED := "SHOP_OWNED"

var item: Item
var _inventory: Inventory
var _is_equipped: Callable  ## (przedmiot: Item) -> bool


func _init(sold: Item, cost: int, inventory: Inventory, is_equipped: Callable) -> void:
	super(cost)
	item = sold
	_inventory = inventory
	_is_equipped = is_equipped


func title() -> String:
	return tr(item.display_name)


func info() -> String:
	var lines := PackedStringArray([tr(item.description)])
	if item.is_usable():
		lines.append(item.effect_text() + "   " + tr("SHOP_IN_BAG") % _inventory.count(item))
	return "\n".join(lines)


func icon() -> Texture2D:
	return item.icon


func done_text() -> String:
	return tr("SHOP_BOUGHT") % title()


func _blocked() -> String:
	if item.is_equippable() and (_inventory.has(item) or _is_equipped.call(item)):
		return OWNED
	return ""


func _deliver() -> void:
	_inventory.add(item)
