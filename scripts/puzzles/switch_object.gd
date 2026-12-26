class_name SwitchObject
extends Interactable
## Rzecz z dwoma ustawieniami, którą bohater przestawia klawiszem akcji (zastawka, lustro).
## Ustawienie to flaga fabularna: brak flagi = tak, jak stało na początku.

@export var flag := ""
@export var effect := "door"  ## dźwięk przestawienia


func _ready() -> void:
	super()
	_refresh()


func is_switched() -> bool:
	return Game.has_flag(flag)


func has_action(_context: TalkContext) -> bool:
	return true


func use() -> bool:
	Sound.play(StringName(effect))
	if is_switched():
		Game.clear_flag(flag)
	else:
		Game.set_flag(flag)
	return true


func _on_flag_set(changed: String) -> void:
	super(changed)
	_refresh()


func _refresh() -> void:
	($Sprite as Sprite2D).flip_h = is_switched()
