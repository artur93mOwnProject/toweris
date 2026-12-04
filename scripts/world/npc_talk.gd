class_name NpcTalk
extends Resource
## Wszystkie rozmowy jednego NPC (dane w data/npcs/*.tres). Wybierana jest pierwsza pasująca,
## więc reguły układamy od najbardziej szczegółowej (np. „zadanie skończone”) do ogólnej.

@export var rules: Array[TalkRule] = []


## Pierwsza rozmowa pasująca do flag albo null, gdy NPC nie ma nic do powiedzenia.
func pick(has_flag: Callable) -> TalkRule:
	for rule in rules:
		if rule.applies(has_flag):
			return rule
	return null
