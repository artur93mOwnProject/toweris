class_name EncounterRules
extends RefCounted
## Kiedy wybucha losowa walka: po wejściu na mapę i po walce `safe_steps` kroków jest bezpiecznych,
## potem każdy krok ma szansę `chance` (0–1). Losowanie przychodzi z zewnątrz, więc regułę da się testować.

var safe_steps: int
var chance: float

var _steps := 0


func _init(rules_safe_steps: int, rules_chance: float) -> void:
	safe_steps = rules_safe_steps
	chance = rules_chance


## Krok bohatera; `roll` to liczba losowa z [0, 1). Zwraca, czy zaczyna się walka (wtedy liczy od nowa).
func step(roll: float) -> bool:
	_steps += 1
	if _steps <= safe_steps or roll >= chance:
		return false
	reset()
	return true


func reset() -> void:
	_steps = 0
