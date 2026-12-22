class_name ItemUse
extends RefCounted
## Użycie przedmiotu z plecaka (mikstura), bez sceny, do testów. Battle pokazuje wynik komunikatem.


## Czy `item` coś teraz da `target`: leczy, a stojący cel ma niepełne HP (nie marnujemy mikstur).
static func can_use(item: Item, target: Battler) -> bool:
	return item.is_usable() and target.is_alive() and target.hp < target.max_hp()


## Zużywa jedną sztukę z `inventory` i działa na `target`; zwraca, ile HP przywrócono
## (0 = nie dało się użyć i nic nie zniknęło).
static func apply(item: Item, target: Battler, inventory: Inventory) -> int:
	if not can_use(item, target) or not inventory.remove(item):
		return 0
	return target.heal(item.heal_amount)
