class_name FleeRule
extends RefCounted
## Ucieczka z walki: pierwsza próba udaje się w połowie przypadków, każda nieudana podnosi szansę
## następnej (potwory się męczą), aż ucieczka jest pewna. Z zasadzki i od bossa uciec się nie da
## (o tym decyduje ten, kto zaczyna walkę).

const BASE_CHANCE := 0.5
const CHANCE_PER_FAIL := 0.25


## Szansa na ucieczkę po `failed` nieudanych próbach w tej walce.
static func chance(failed: int) -> float:
	return minf(BASE_CHANCE + CHANCE_PER_FAIL * failed, 1.0)


## Czy próba się udała; `roll` to losowa liczba z [0, 1).
static func succeeds(failed: int, roll: float) -> bool:
	return roll < chance(failed)
