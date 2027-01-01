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
var has_charged := false  ## czy już coś szykował (od tej pory `move` to ostatni cios)
var broken := false
var closed: Array[EnemyMove] = []  ## ciosy, których teraz nie wolno szykować (TeamRules.closed_moves)
var struck_by: Array[Battler] = []  ## kto trafił potwora, odkąd szykuje obecny cios (TeamRules)
var gets_up_fast := false  ## przełamany nie traci tury, tylko wstaje i od razu bije (BossRage)
var _skip_next := false
var _opening := false  # druga część walki: pierwszy szykowany cios to zawsze pierwszy z nowej listy, bez losowania
var _resting := false
var _moves: Array[EnemyMove] = []


## `heavy` i kolejne ciosy `others`; który teraz, losuje się przy każdym szykowaniu.
func _init(heavy: EnemyMove, others: Array[EnemyMove] = []) -> void:
	_moves.append(heavy)
	_moves.append_array(others)
	move = heavy


## Od teraz szykuje tylko ten cios (rywal, który przestał się oszczędzać).
func only(finisher: EnemyMove) -> void:
	switch_to([finisher])


## Od teraz szykuje ciosy z tej listy (druga część walki z bossem).
func switch_to(moves: Array[EnemyMove]) -> void:
	_moves = moves.duplicate()
	move = _moves[0]
	_opening = _moves.size() > 1
	has_charged = false  # z nowej listy jeszcze nic nie było, więc nic się nie powtarza


func moves() -> Array[EnemyMove]:
	return _moves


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
	var open := _moves.filter(func(m: EnemyMove) -> bool: return not closed.has(m))
	if _opening and open.has(_moves[0]):
		_opening = false
		return _start(_moves[0])
	if not open.is_empty() and rng.randf() < move.chance:
		# przy jednym ciosie bez dodatkowego losowania (powtarzalne testy)
		return _start(open[rng.randi() % open.size()] if open.size() > 1 else open[0])
	return Action.ATTACK


func _start(chosen: EnemyMove) -> Action:
	charging = true
	has_charged = true
	struck_by.clear()
	move = chosen
	return Action.CHARGE


## Przełamanie: szykowany cios przepada, potwór traci następną turę (`gets_up_fast`: następna to zwykły cios).
func shatter() -> void:
	charging = false
	target = null
	broken = true
	_skip_next = not gets_up_fast
	_resting = gets_up_fast
