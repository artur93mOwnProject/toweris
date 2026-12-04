class_name FlagVisibility
extends CanvasItem
## Pokazuje albo chowa element mapy zależnie od flagi fabularnej (np. siekiera znika z pieńka,
## gdy bohater ją weźmie). Działa od razu po wejściu na mapę i w chwili ustawienia flagi.

@export var flag := ""
@export var visible_when_set := false  ## false = widoczny, dopóki flagi nie ma


func _ready() -> void:
	_update()
	Game.flag_set.connect(_on_flag_set)  # połączenia z metodami znikają same, gdy węzeł zniknie


func _on_flag_set(_flag: String) -> void:
	_update()


func _update() -> void:
	visible = Game.has_flag(flag) == visible_when_set
