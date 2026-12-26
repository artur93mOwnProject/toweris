class_name MapGoal
extends RefCounted
## Cel do zaznaczenia na mapie: kratki i znacznik („!”, „?”, błysk).

var cells := Rect2i()
var marker := TalkRule.Marker.NONE
var talk: Talk  ## rozmowa osoby albo rzeczy na bieżącej mapie; null, gdy cel to przejście


func _init(goal_cells: Rect2i, goal_marker: TalkRule.Marker, goal_talk: Talk = null) -> void:
	cells = goal_cells
	marker = goal_marker
	talk = goal_talk


## Mieszkańcy chodzą po wsi: cel przenosi się tam, gdzie osoba jest teraz. `whereabouts`: Talk -> kratka.
func follow(whereabouts: Dictionary[Talk, Vector2i]) -> void:
	if talk != null and whereabouts.has(talk):
		cells = Rect2i(whereabouts[talk], Vector2i.ONE)
