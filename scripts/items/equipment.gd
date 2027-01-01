class_name Equipment
extends RefCounted
## Założone przedmioty jednej postaci (po jednym na miejsce: broń, tarcza, hełm, ...) i suma ich premii
## do statystyk. Zakładanie zabiera przedmiot z plecaka, zdejmowanie oddaje go do plecaka.

signal changed

## Miejsca na ciele w kolejności wyświetlania (bez Item.Slot.NONE).
const SLOTS: Array[Item.Slot] = [
	Item.Slot.HELMET, Item.Slot.BADGE, Item.Slot.ARMOR, Item.Slot.WEAPON, Item.Slot.SHIELD, Item.Slot.BOOTS,
]

var keepsakes: Array[Item] = []  ## pamiątki z plecaka, których premie też się liczą (ustawia Keepsakes)

var _worn: Dictionary[int, Item] = {}  ## Item.Slot -> założony przedmiot

## Skrót do broni (walka i umiejętności patrzą na rodzaj broni).
var weapon: Item:
	get:
		return item_in(Item.Slot.WEAPON)
	set(value):
		_put(Item.Slot.WEAPON, value)


## Przedmiot założony w miejscu `slot`; null = puste.
func item_in(slot: Item.Slot) -> Item:
	return _worn.get(slot)


## Czy ten przedmiot jest założony w którymkolwiek miejscu.
func has_item(item: Item) -> bool:
	return item != null and _worn.values().has(item)


func attack_bonus() -> int:
	return stat_bonus(&"attack_bonus")


## Suma premii założonych rzeczy i pamiątek do statystyki: `property` to pole Item, np. &"defense_bonus".
func stat_bonus(property: StringName) -> int:
	var total := 0
	for item: Item in _worn.values() + keepsakes:
		total += int(item.get(property))
	return total


## Zakłada przedmiot z plecaka w jego miejscu; poprzednio założony wraca do plecaka.
## false = nie da się założyć (nie jest w plecaku albo nie ma miejsca na ciele).
func equip(item: Item, inventory: Inventory) -> bool:
	if item == null or not item.is_equippable() or not inventory.remove(item):
		return false
	var previous := item_in(item.slot)
	if previous:
		inventory.add(previous)
	_put(item.slot, item)
	changed.emit()
	return true


## Zdejmuje rzecz z miejsca `slot` do plecaka; false = nic tam nie było.
func unequip(slot: Item.Slot, inventory: Inventory) -> bool:
	var item := item_in(slot)
	if item == null:
		return false
	inventory.add(item)
	_put(slot, null)
	changed.emit()
	return true


## Wybór w menu dla miejsca: pasujące rzeczy z plecaka (bez powtórzeń), a na końcu null = „zdejmij”,
## gdy coś jest założone. `fits`: (item: Item) -> bool, czy postać umie tego używać; pusty = wszystko pasuje.
func choices(slot: Item.Slot, inventory: Inventory, fits := Callable()) -> Array[Item]:
	var result: Array[Item] = []
	for item in inventory.for_slot(slot):
		if not result.has(item) and (not fits.is_valid() or fits.call(item)):
			result.append(item)
	if item_in(slot):
		result.append(null)
	return result


func _put(slot: Item.Slot, item: Item) -> void:
	if item:
		_worn[slot] = item
	else:
		_worn.erase(slot)
