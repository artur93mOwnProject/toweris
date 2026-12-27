class_name SkillTreeCursor
extends RefCounted
## Kursor na kwiecie umiejętności bez sceny (do testów): miejsce to płatek, pierścień (etap) i strona.
## W lewo i w prawo kursor chodzi po umiejętnościach pierścienia; za ostatnią w płatku przechodzi na
## sąsiedni płatek (kwiat się wtedy obraca, żeby aktywny płatek był na górze). W górę i w dół zmienia
## pierścień (na górnym płatku: w górę = na zewnątrz).

const PETALS := 5  ## Petal.ORDER.size()
const RINGS := 4  ## etapy bloomu

var petal := 0
var stage := 0
var side := 0  ## 0 lewa, 1 prawa (patrząc na płatek na górze); na ostatnim pierścieniu tylko 0, na osi płatka


## Krok w lewo (-1) albo w prawo (+1); zwraca, o ile płatków trzeba obrócić kwiat (0 albo ±1).
func move_side(step: int) -> int:
	var target := side + step
	if target >= 0 and target < SkillLoadout.RING_SLOTS[stage]:
		side = target
		return 0
	petal = posmod(petal + step, PETALS)
	side = 0 if step > 0 else SkillLoadout.RING_SLOTS[stage] - 1  # wchodzimy od strony, z której przyszliśmy
	return step


## Krok na zewnątrz (+1) albo do środka (-1), w granicach pierścieni.
func move_ring(step: int) -> void:
	stage = clampi(stage + step, 0, RINGS - 1)
	side = mini(side, SkillLoadout.RING_SLOTS[stage] - 1)  # ostatni pierścień ma jedno miejsce
