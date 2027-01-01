class_name FightTerms
extends RefCounted
## Warunki walki z potworem albo rywalem z mapy (bez sceny, do testów): kto w niej staje, czy wolno uciec i sięgnąć
## do plecaka i kiedy jest zaliczona. Zwykła walka; walka na próbę (Monster.spar), której przegrana nic nie kosztuje
## i która liczy się bez względu na wynik; próba kandydata (Monster.trial): sam na sam, do powtórzenia aż do wygranej; walka bez kary (Monster.forgiving): cała
## drużyna, przegrana nic nie kosztuje, do powtórzenia aż do wygranej.

var spar := false
var trial := false
var forgiving := false


func _init(is_spar := false, is_trial := false, is_forgiving := false) -> void:
	spar = is_spar
	trial = is_trial
	forgiving = is_forgiving


## Czy przegrana nic nie kosztuje (Spar).
func is_free() -> bool:
	return spar or trial or forgiving


## Kto walczy: cała drużyna, a w próbie tylko pierwszy bohater.
func fighters(party: Array[Battler]) -> Array[Battler]:
	return party.slice(0, 1) if trial else party


## Plecak w walce; w próbie zamknięty (null), bo liczy się to, co bohater umie i ma na sobie.
func bag(inventory: Inventory) -> Inventory:
	return null if trial else inventory


func allows_fleeing(asked: bool) -> bool:
	return asked and not trial


## Czy walka jest zaliczona (ustawia Monster.defeat_flag): wygrana zawsze, przegrana tylko w walce na próbę.
func is_done(won: bool) -> bool:
	return won or (spar and not trial)
