class_name SunLens
extends EmberLamp
## Soczewka na dworze: łapie słońce i sama wysyła promień. Nie da się jej zgasić i nie potrzebuje iskry bohatera.


func is_lit() -> bool:
	return true


## Nic się nie przestawia: zostaje zwykła rozmowa.
func use() -> bool:
	return false
