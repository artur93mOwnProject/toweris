class_name BattlerStats
extends Resource
## Statystyki uczestnika walki (bohater albo potwór). Pliki w data/battlers/.

@export var display_name := ""
@export var max_hp := 10
@export var attack_min := 1
@export var attack_max := 2
@export var battle_texture: Texture2D  # bohaterowie patrzą w lewo (west), potwory w prawo/przód
