class_name Chest
extends Interactable
## Skrzynia na mapie: dopóki nikt do niej nie zajrzał, stoi zamknięta, a po rozmowie ustawiającej flagę
## (zabrany skarb, przeczytany dziennik) stoi otwarta, także po powrocie na mapę i po wczytaniu zapisu.

@export var open_texture: Texture2D

@onready var _sprite := $Sprite as Sprite2D


func _ready() -> void:
	super()
	_update_look()


## Czy do skrzyni już zajrzano: któraś z jej rozmów ustawiła swoją flagę. `has_flag`: (flag) -> bool.
static func is_opened(chest_talk: Talk, has_flag: Callable) -> bool:
	if chest_talk == null:
		return false
	for rule in chest_talk.rules:
		if not rule.sets_flag.is_empty() and has_flag.call(rule.sets_flag):
			return true
	return false


func _on_flag_set(flag: String) -> void:
	super(flag)
	_update_look()


func _update_look() -> void:
	if is_opened(talk, Game.has_flag):
		_sprite.texture = open_texture
