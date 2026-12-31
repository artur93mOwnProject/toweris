class_name EveningLight
extends Node
## Wieczór na mapie w plenerze: przygasza światło dnia (OutdoorAmbience) i chowa słońce, dopóki nie minie noc.
## Z innym `tint` to też inna pora, np. świt.
## Stawiamy na mapie obok klimatu. Z `from_flag` wieczór zaczyna się dopiero od tej flagi, a z `until_flag` po ustawieniu tej flagi mapa wczytuje się już za dnia.

const DUSK := Color(0.6, 0.58, 0.84)
const SUNNY: Array[String] = ["CloudShadows", "SunShafts", "SunGlow"]

@export var tint := DUSK
@export var hides_sun := true
@export var from_flag := ""
@export var until_flag := ""


func _ready() -> void:
	if not is_evening(Game.has_flag):
		return
	for sibling in get_parent().get_children():
		if sibling is OutdoorAmbience:
			_dim(sibling)


## `has_flag`: funkcja (flag: String) -> bool, w grze Game.has_flag.
func is_evening(has_flag: Callable) -> bool:
	return FlagGate.new(from_flag, until_flag).is_open(has_flag)


func _dim(ambience: OutdoorAmbience) -> void:
	(ambience.get_node("DaylightTint") as CanvasModulate).color = tint
	if not hides_sun:
		return
	for part in SUNNY:
		(ambience.get_node(part) as CanvasItem).hide()
