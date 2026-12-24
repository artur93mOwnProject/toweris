class_name FireRules
extends RefCounted
## Ogień poza zwykłym ciosem (bez sceny, do testów): tarcza, która parzy atakującego, i tlący się żar.
## Liczy się od ataku podpalającego i słabości celu; pancerz go nie zatrzymuje.


## Obrażenia od ognia: część `share` średniego ciosu `source`, razy słabość albo odporność `target`.
static func damage(source: Battler, target: Battler, share: float) -> int:
	var average := (source.damage_min() + source.damage_max()) / 2.0
	return Element.apply(maxi(roundi(average * share), 1), Element.affinity(target.stats, Element.Kind.FIRE))


## Tarcza z ognia trafionego `target` parzy `attacker` (gaśnie, gdy cios go powalił); zwraca zabrane HP.
static func scorch(attacker: Battler, target: Battler) -> int:
	if not target.is_alive() or not target.status.has(StatusSet.Kind.FLAME_SHIELD):
		return 0
	return attacker.take_damage(damage(target, attacker, target.status.value(StatusSet.Kind.FLAME_SHIELD)))


## Żar na końcu tury podpalonego; zwraca zabrane HP (może powalić).
static func burn_tick(battler: Battler) -> int:
	if not battler.is_alive() or not battler.status.acts(StatusSet.Kind.BURNING):
		return 0
	return battler.take_damage(int(battler.status.value(StatusSet.Kind.BURNING)))
