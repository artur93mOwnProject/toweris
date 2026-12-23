class_name CruxGauge
extends RefCounted
## Pasek Crux postaci (bez sceny, do testów): napełnia się od ciosów zadanych i otrzymanych w walce,
## pełny pozwala raz użyć ciosu Crux (BattlerStats.crux_skill). Każda walka zaczyna się od pustego paska,
## więc Crux pojawia się w długich, trudnych walkach.

const FULL := 100
const TAKEN_RATE := 100.0  ## otrzymane obrażenia równe całemu max HP postaci napełniają cały pasek
const DEALT_RATE := 50.0  ## zadane obrażenia równe całemu max HP celu napełniają pół paska
const BREAK_BONUS := 50  ## tyle daje przełamanie wroga

var value := 0  ## 0–FULL


func is_full() -> bool:
	return value >= FULL


## Zapełnienie 0–1 do wyświetlenia (złoty środek kwiatu).
func fill() -> float:
	return float(value) / FULL


## Postać dostała `damage` obrażeń przy swoim max HP `max_hp`.
func on_taken(damage: int, max_hp: int) -> void:
	_add(damage, max_hp, TAKEN_RATE)


## Postać zadała `damage` obrażeń celowi o max HP `target_max_hp`.
func on_dealt(damage: int, target_max_hp: int) -> void:
	_add(damage, target_max_hp, DEALT_RATE)


## Postać przełamała wroga (dobra odpowiedź na jego zamiar): pół paska naraz.
func on_break() -> void:
	value = mini(value + BREAK_BONUS, FULL)


## Cios Crux zużywa cały pasek.
func spend() -> void:
	value = 0


func reset() -> void:
	value = 0


func _add(damage: int, max_hp: int, rate: float) -> void:
	if damage <= 0 or max_hp <= 0:
		return
	value = mini(value + ceili(damage * rate / max_hp), FULL)
