class_name ItemOffer
extends Offer
## Przedmiot na sprzedaż. Każdy można kupić dowolną liczbę razy (np. ta sama broń dla kilku postaci).

var item: Item
var _inventory: Inventory


func _init(sold: Item, cost: int, inventory: Inventory) -> void:
	super(cost)
	item = sold
	_inventory = inventory


func title() -> String:
	return tr(item.display_name)


func info() -> String:
	var lines := PackedStringArray([tr(item.description)])
	var in_bag := tr("SHOP_IN_BAG") % _inventory.count(item)
	lines.append(item.effect_text() + "   " + in_bag if item.is_usable() else in_bag)
	return "\n".join(lines)


func icon() -> Texture2D:
	return item.icon


func done_text() -> String:
	return tr("SHOP_BOUGHT") % title()


func _deliver() -> void:
	_inventory.add(item)
