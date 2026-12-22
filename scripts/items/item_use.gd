class_name ItemUse
extends RefCounted
## Użycie przedmiotu z plecaka (mikstura, kamień), bez sceny, do testów. Battle pokazuje wynik komunikatem.


## Czy `user` może teraz użyć `item`: mikstura leczy tylko stojącego z niepełnym HP (nie marnujemy jej),
## kamieniem rzuca każdy stojący.
static func can_use(item: Item, user: Battler) -> bool:
	if not user.is_alive():
		return false
	if item.is_throwable():
		return true
	return item.heal_amount > 0 and user.hp < user.max_hp()


## Zużywa miksturę z `inventory` i leczy `target`; zwraca, ile HP przywrócono
## (0 = nie dało się użyć i nic nie zniknęło).
static func apply(item: Item, target: Battler, inventory: Inventory) -> int:
	if item.is_throwable() or not can_use(item, target) or not inventory.remove(item):
		return 0
	return target.heal(item.heal_amount)


## Rzut w `target`: zużywa jedną sztukę i zadaje obrażenia przedmiotu (bez krytyka, uniku i Obrony).
## Cały pancerz odbija rzut (sztuka i tak przepada). null = nie było czym albo w kogo rzucić.
static func throw_at(item: Item, target: Battler, inventory: Inventory, rng: RandomNumberGenerator) -> StrikeResult:
	if not item.is_throwable() or not target.is_alive() or not inventory.remove(item):
		return null
	var result := StrikeResult.new()
	if target.has_guard_up():
		result.blocked = true
	else:
		result.damage = target.take_damage(rng.randi_range(item.throw_min, item.throw_max))
	return result
