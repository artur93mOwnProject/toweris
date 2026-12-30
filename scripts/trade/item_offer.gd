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
	if item.is_usable():
		lines.append(item.effect_text())
	lines.append(tr("SHOP_IN_BAG") % _inventory.count(item))
	return "\n".join(lines)


func shelf() -> Shelf:
	if item.slot == Item.Slot.WEAPON:
		return Shelf.WEAPONS
	return Shelf.WEAR if item.is_equippable() else Shelf.SUPPLIES


func icon() -> Texture2D:
	return ItemLook.tile(item)


func tint() -> Color:
	return ItemLook.tint(item)


func subtitle() -> String:
	return tr(ItemLook.kind_key(item))


func done_text() -> String:
	return tr("SHOP_BOUGHT") % title()


func _deliver() -> void:
	_inventory.add(item)
