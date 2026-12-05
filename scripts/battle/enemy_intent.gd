class_name EnemyIntent
extends RefCounted
## Co potwór zrobi w tej rundzie (ikona nad nim w walce), żeby gracz mógł zaplanować ruch.
## Na razie potwory tylko atakują; pancerz pokazuje, za ile rund odrośnie.

enum Kind { ATTACK }


static func kind(_enemy: Battler) -> Kind:
	return Kind.ATTACK


## Za ile rund odrośnie rozbity pancerz (0 = pancerz cały albo potwór go nie ma).
static func guard_returns_in(enemy: Battler) -> int:
	return enemy.guard.turns_left if enemy.guard else 0
