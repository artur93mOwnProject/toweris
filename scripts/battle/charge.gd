class_name Charge
extends RefCounted
## Zamiary potwora z mocnym ciosem (bez sceny, do testów): szykuje się, uderza, potem musi odsapnąć
## jedną zwykłą turę. Przełamany (dobra odpowiedź bohatera) traci turę i do następnej własnej akcji
## dostaje mocniej.

enum Action { ATTACK, CHARGE, RELEASE, SKIP }

const BROKEN_MULTIPLIER := 1.5  ## tyle razy mocniej dostaje przełamany

var move: EnemyMove
var charging := false
var broken := false
var gets_up_fast := false  ## przełamany nie traci tury, tylko wstaje i od razu bije (BossRage)
var _skip_next := false
var _resting := false


func _init(heavy: EnemyMove) -> void:
	move = heavy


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
		return Action.CHARGE
	return Action.ATTACK


## Przełamanie: szykowany cios przepada, potwór traci następną turę (`gets_up_fast`: następna to zwykły cios).
func shatter() -> void:
	charging = false
	broken = true
	_skip_next = not gets_up_fast
	_resting = gets_up_fast
