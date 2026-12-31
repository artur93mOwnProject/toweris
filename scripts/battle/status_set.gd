class_name StatusSet
extends RefCounted
## Efekty nałożone na uczestnika walki (wzmocnienia i osłabienia). Czas liczy się w turach właściciela:
## efekt maleje na końcu jego tury, ale nie w tej, w której został nałożony.

enum Kind {
	POWER_UP,  ## zadaje więcej obrażeń (Bloom Aura)
	WEAKENED,  ## zadaje mniej obrażeń (Weaken)
	MARKED,  ## dostaje więcej obrażeń (Thorn Mark)
	PROTECTED,  ## dostaje mniej obrażeń (Guard Stance)
	COUNTER,  ## oddaje pierwszy otrzymany cios (Counter)
	SNARED,  ## traci turę (Snare)
	SAPLING,  ## sadzonka bije wroga na końcu tury właściciela (Sapling)
	POISONED,  ## traci HP na końcu swojej tury (zarodniki grzybka)
	FLAME_SHIELD,  ## parzy każdego, kto go uderzy (Flame Shield)
	BURNING,  ## traci HP od ognia na końcu swojej tury, także pod pancerzem (Smoulder)
	HELD,  ## oplątany korzeniami strażnika: traci tury, aż ktoś je zerwie (RootGrip)
	BLINDED,  ## często pudłuje (pył ćmy); wartość = szansa pudła
}

var _turns := {}  ## Kind -> ile tur zostało
var _values := {}  ## Kind -> siła efektu (ułamek, np. 0.3 = 30%)
var _fresh := {}  ## Kind nałożone w bieżącej turze właściciela


## Nakłada efekt (ponowne nałożenie odnawia czas i siłę). `own_turn` = właściciel właśnie ma turę.
func add(kind: Kind, turns: int, value := 0.0, own_turn := false) -> void:
	_turns[kind] = turns
	_values[kind] = value
	if own_turn:
		_fresh[kind] = true
	else:
		_fresh.erase(kind)


func has(kind: Kind) -> bool:
	return _turns.has(kind)


## Czy efekt, który sam coś robi (sadzonka), działa na końcu tej tury: nie w turze, w której go nałożono.
func acts(kind: Kind) -> bool:
	return has(kind) and not _fresh.has(kind)


func value(kind: Kind) -> float:
	return _values.get(kind, 0.0)


func turns_left(kind: Kind) -> int:
	return _turns.get(kind, 0)


func remove(kind: Kind) -> void:
	_turns.erase(kind)
	_values.erase(kind)
	_fresh.erase(kind)


func clear() -> void:
	_turns.clear()
	_values.clear()
	_fresh.clear()


## Koniec tury właściciela: czas efektów maleje, wygasłe znikają.
func end_turn() -> void:
	for kind: Kind in _turns.keys():
		if _fresh.has(kind):
			continue
		_turns[kind] -= 1
		if _turns[kind] <= 0:
			remove(kind)
	_fresh.clear()


## Mnożnik obrażeń, które właściciel zadaje.
func dealt_multiplier() -> float:
	return (1.0 + value(Kind.POWER_UP)) * (1.0 - value(Kind.WEAKENED))


## Mnożnik obrażeń, które właściciel dostaje; `pierced` = cios przebija postawę obronną.
func taken_multiplier(pierced := false) -> float:
	return (1.0 + value(Kind.MARKED)) * (1.0 - (0.0 if pierced else value(Kind.PROTECTED)))
