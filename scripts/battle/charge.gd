class_name Charge
extends RefCounted
## Zamiary potwora z mocnym ciosem (bez sceny, do testów): szykuje się, uderza, potem musi odsapnąć
## jedną zwykłą turę. Przełamany (dobra odpowiedź bohatera) traci turę i do następnej własnej akcji
## dostaje mocniej.

enum Action { ATTACK, CHARGE, RELEASE, SKIP }

const BROKEN_MULTIPLIER := 1.5  ## tyle razy mocniej dostaje przełamany

var move: EnemyMove  ## szykowany (albo ostatni) mocny cios
var target: Battler  ## kogo dosięgnie szykowany cios (BattleRules.aim); null = jeszcze nie wiadomo
var charging := false
var broken := false
var gets_up_fast := false  ## przełamany nie traci tury, tylko wstaje i od razu bije (BossRage)
var _skip_next := false
var _resting := false
var _moves: Array[EnemyMove] = []


## `heavy` i kolejne ciosy `others`; który teraz, losuje się przy każdym szykowaniu.
func _init(heavy: EnemyMove, others: Array[EnemyMove] = []) -> void:
	_moves.append(heavy)
	_moves.append_array(others)
	move = heavy


## Od teraz szykuje tylko ten cios (rywal, który przestał się oszczędzać).
func only(finisher: EnemyMove) -> void:
	_moves = [finisher]
	move = finisher


## Co potwór robi w swojej turze (zmienia stan). Losowanie tylko, gdy może zacząć szykować.
func next(rng: RandomNumberGenerator) -> Action:
	if _skip_next:
		_skip_next = false
		return Action.SKIP
	broken = false
	if charging:
		charging = false
		_resting = true
		return Action.RELEASE
	if _resting:
		_resting = false
		return Action.ATTACK
	if rng.randf() < move.chance:
		charging = true
		if _moves.size() > 1:  # przy jednym ciosie bez dodatkowego losowania (powtarzalne testy)
			move = _moves[rng.randi() % _moves.size()]
		return Action.CHARGE
	return Action.ATTACK


## Przełamanie: szykowany cios przepada, potwór traci następną turę (`gets_up_fast`: następna to zwykły cios).
func shatter() -> void:
	charging = false
	target = null
	broken = true
	_skip_next = not gets_up_fast
	_resting = gets_up_fast
