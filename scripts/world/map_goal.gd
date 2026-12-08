class_name MapGoal
extends RefCounted
## Cel do zaznaczenia na mapie: kratki i znacznik („!”, „?”, błysk).

var cells := Rect2i()
var marker := TalkRule.Marker.NONE


func _init(goal_cells: Rect2i, goal_marker: TalkRule.Marker) -> void:
	cells = goal_cells
	marker = goal_marker
