class_name EnemyIntent
extends RefCounted
## Co widać nad potworem, żeby gracz mógł zaplanować ruch: zwykły atak, szykowany mocny cios albo
## przełamanie; pancerz pokazuje, za ile rund odrośnie.

enum Kind { ATTACK, CHARGE, BROKEN }


static func kind(enemy: Battler) -> Kind:
	if enemy.is_broken():
		return Kind.BROKEN
	if enemy.is_charging():
		return Kind.CHARGE
	return Kind.ATTACK


## Za ile rund odrośnie rozbity pancerz (0 = pancerz cały albo potwór go nie ma).
static func guard_returns_in(enemy: Battler) -> int:
	return enemy.guard.turns_left if enemy.guard else 0
