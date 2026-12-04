class_name Talk
extends Resource
## Wszystkie rozmowy jednej postaci albo obiektu (dane w data/talks/*.tres). Wybierana jest pierwsza pasująca,
## więc reguły układamy od najbardziej szczegółowej (np. „zadanie skończone”) do ogólnej.

@export var rules: Array[TalkRule] = []


## Pierwsza rozmowa pasująca do stanu gry albo null, gdy nie ma nic do powiedzenia.
func pick(context: TalkContext) -> TalkRule:
	for rule in rules:
		if rule.applies(context):
			return rule
	return null
