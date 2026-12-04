class_name Talk
extends Resource
## Wszystkie rozmowy jednej postaci albo obiektu (dane w data/talks/*.tres). Wybierana jest pierwsza pasująca,
## więc reguły układamy od najbardziej szczegółowej (np. „zadanie skończone”) do ogólnej.

@export var rules: Array[TalkRule] = []


## Pierwsza rozmowa pasująca do flag albo null, gdy nie ma nic do powiedzenia.
func pick(has_flag: Callable) -> TalkRule:
	for rule in rules:
		if rule.applies(has_flag):
			return rule
	return null
