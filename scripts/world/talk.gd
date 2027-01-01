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


## Znacznik do pokazania nad postacią: ten z rozmowy, która teraz by się odbyła.
func marker(context: TalkContext) -> TalkRule.Marker:
	var rule := pick(context)
	return TalkRule.Marker.NONE if rule == null else rule.marker


## Czy ta postać w ogóle miewa znacznik albo dymek (inaczej nie trzeba tworzyć widoku).
func has_markers() -> bool:
	return rules.any(func(rule: TalkRule) -> bool:
			return rule.marker != TalkRule.Marker.NONE or MarkerLook.of(rule) != MarkerLook.Kind.NONE)
