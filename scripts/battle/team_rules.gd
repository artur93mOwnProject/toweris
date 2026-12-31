class_name TeamRules
extends RefCounted
## Zasady walki we dwóch (bez sceny, do testów): ciosy, które przerywa dopiero trafienie dwóch różnych bohaterów,
## i których z nich potwór nie szykuje, gdy nie miałby kto na nie odpowiedzieć.

const PAIR := 2  ## tylu bohaterów musi trafić
const REPEATS_FROM := 3  ## potwór z tyloma ciosami nie robi tego samego dwa razy z rzędu


## `hitter` trafił szykującego się `target`; zwraca, czy to już wspólny cios, który przerywa szykowanie.
static func note_hit(hitter: Battler, target: Battler) -> bool:
	if not target.is_charging():
		return false
	var hitters := target.charge.struck_by
	if not hitters.has(hitter):
		hitters.append(hitter)
	return target.charge.move.breaks_on_both and hitters.size() >= PAIR


## Bohaterowie, którzy mogą teraz działać (stoją i nic ich nie oplata).
static func free_heroes(party: Array[Battler]) -> Array[Battler]:
	return party.filter(func(b: Battler) -> bool: return b.is_alive() and not b.status.has(StatusSet.Kind.HELD))


## Ciosy, których `enemy` teraz nie szykuje: na oplot i na cios dla dwojga musi mieć kto odpowiedzieć.
static func closed_moves(enemy: Battler, party: Array[Battler]) -> Array[EnemyMove]:
	var result: Array[EnemyMove] = []
	var moves := enemy.charge.moves()
	var alone := free_heroes(party).size() < PAIR
	for move in moves:
		if alone and (move.grip or move.breaks_on_both):
			result.append(move)
	if moves.size() >= REPEATS_FROM and enemy.charge.has_charged and not result.has(enemy.charge.move) \
			and moves.size() - result.size() > 1:
		result.append(enemy.charge.move)
	return result
