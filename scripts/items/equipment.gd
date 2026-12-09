class_name Equipment
extends RefCounted
## Założone przedmioty jednej postaci (na razie tylko broń) i ich premie do statystyk.
## Zakładanie zabiera przedmiot z plecaka, zdejmowanie oddaje go do plecaka.

signal changed

var weapon: Item


func attack_bonus() -> int:
	return weapon.attack_bonus if weapon else 0


## Premia założonych rzeczy do statystyki: `property` to pole Item, np. &"defense_bonus".
func stat_bonus(property: StringName) -> int:
	return int(weapon.get(property)) if weapon else 0


## Zakłada przedmiot z plecaka; poprzednio założony wraca do plecaka. false = nie da się założyć.
func equip(item: Item, inventory: Inventory) -> bool:
	if item == null or item.slot != Item.Slot.WEAPON or not inventory.remove(item):
		return false
	if weapon:
		inventory.add(weapon)
	weapon = item
	changed.emit()
	return true


## Wybór broni w menu: bronie z plecaka, a na końcu null = „zdejmij”, gdy coś jest założone.
func weapon_choices(inventory: Inventory) -> Array[Item]:
	var choices := inventory.for_slot(Item.Slot.WEAPON)
	if weapon:
		choices.append(null)
	return choices


## Zdejmuje broń do plecaka; false = nic nie było założone.
func unequip_weapon(inventory: Inventory) -> bool:
	if weapon == null:
		return false
	inventory.add(weapon)
	weapon = null
	changed.emit()
	return true
