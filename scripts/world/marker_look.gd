class_name MarkerLook
extends RefCounted
## Jaki znak w dymku pasuje do rozmowy (TalkRule). Jeden na postać, zawsze najważniejszy: walka, nagroda do odebrania,
## główne zadanie, poboczne, odpoczynek, nowina. PICKUP nie ma dymka, tylko błysk (QuestMarkerArt).

enum Kind { NONE, FIGHT, TURN_IN, MAIN, SIDE, REST, NEWS }

const ICONS := {
	Kind.FIGHT: preload("res://assets/ui/marker/fight.png"),
	Kind.TURN_IN: preload("res://assets/ui/marker/turn_in.png"),
	Kind.MAIN: preload("res://assets/ui/marker/main.png"),
	Kind.SIDE: preload("res://assets/ui/marker/side.png"),
	Kind.REST: preload("res://assets/ui/marker/rest.png"),
	Kind.NEWS: preload("res://assets/ui/marker/news.png"),
}


static func of(rule: TalkRule) -> Kind:
	if rule == null or rule.marker == TalkRule.Marker.PICKUP:
		return Kind.NONE
	if rule.marker == TalkRule.Marker.NONE:
		return Kind.REST if rule.rests else Kind.NEWS if rule.news else Kind.NONE
	if rule.duel:
		return Kind.FIGHT
	if rule.marker == TalkRule.Marker.TURN_IN and not rule.step:
		return Kind.TURN_IN
	return Kind.SIDE if rule.side else Kind.MAIN
