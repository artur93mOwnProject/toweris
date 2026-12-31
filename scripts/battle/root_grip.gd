class_name RootGrip
extends RefCounted
## Oplot strażnika (bez sceny, do testów): korzenie trzymają jednego bohatera, który traci tury i HP, aż korzenie pękną.
## Korzenie to osobny cel z własnym HP (EnemyMove.grip): bije w nie wolny partner, a oplątany szarpie się w swojej turze.
## Gdy partner padnie, korzenie puszczają: jeden bohater nie miałby jak odpowiedzieć. Korzystają z tego Battle i DuoSim.

const STRUGGLE := 0.5  ## szarpnięcie to taka część zwykłego ciosu

var held: Battler
var roots: Battler


## Czy korzenie mogą chwycić `target`: tylko gdy ktoś inny z drużyny jest wolny i może go wyrwać.
static func can_seize(party: Array[Battler], target: Battler) -> bool:
	return target.is_alive() and TeamRules.free_heroes(party).size() >= TeamRules.PAIR


func _init(target: Battler, move: EnemyMove) -> void:
	held = target
	roots = Battler.new(move.grip)
	target.defending = false
	target.status.add(StatusSet.Kind.HELD, move.grip_turns, move.grip_squeeze)


## Oplątany szarpie się w swojej turze; zwraca, ile HP straciły korzenie.
func struggle(rng: RandomNumberGenerator) -> int:
	return roots.take_damage(maxi(roundi(held.roll_attack(rng) * STRUGGLE), 1))


## Koniec tury oplątanego: korzenie ściskają (mogą powalić); zwraca zabrane HP.
func squeeze() -> int:
	if not is_holding():
		return 0
	return held.take_damage(int(held.status.value(StatusSet.Kind.HELD)))


func is_holding() -> bool:
	return roots.is_alive() and held.is_alive() and held.status.has(StatusSet.Kind.HELD)


## Czy korzenie właśnie puszczają: zerwane, minął czas, ktoś z dwojga padł.
func is_over(party: Array[Battler]) -> bool:
	return not is_holding() or BattleRules.standing(party).size() < TeamRules.PAIR


func let_go() -> void:
	held.status.remove(StatusSet.Kind.HELD)
	roots.hp = 0
