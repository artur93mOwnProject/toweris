class_name ActionHighlight
extends Node
## Obrysowuje obiekt, na który bohater patrzy, gdy klawisz akcji coś teraz zrobi.
## Jeden na mapę (dodaje go FloorMap), wspólny dla wszystkich postaci i przedmiotów.

signal highlighted  ## właśnie pojawił się obrys wokół obiektu

var _hero: Hero
var _target: Interactable
var _outline: TargetOutline


func _init(hero: Hero) -> void:
	_hero = hero
	process_mode = Node.PROCESS_MODE_ALWAYS  # obrys musi zniknąć także, gdy świat stoi (menu, dialog)


func _process(_delta: float) -> void:
	var target := _find_target()
	if target == _target and (target == null or is_instance_valid(_outline)):
		return
	if is_instance_valid(_outline):
		_outline.queue_free()
	_target = target
	_outline = null
	if target:
		_outline = TargetOutline.attach(target)
		highlighted.emit()


## Obiekt przed bohaterem, z którym da się teraz coś zrobić; inaczej null.
func _find_target() -> Interactable:
	if get_tree().paused or DialogueService.is_playing or Game.changing_map or _hero.is_moving():
		return null
	var context := TalkContext.new(Game.has_flag, Game.is_equipped)
	for target: Interactable in get_tree().get_nodes_in_group("interactables"):
		if target.addressed_at(_hero.cell + _hero.facing) and target.accepts(_hero.facing) and target.has_action(context):
			return target
	return null
