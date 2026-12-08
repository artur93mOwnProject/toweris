class_name ActionPrompt
extends Node2D
## Dymek z klawiszem akcji obok obiektu, na który bohater patrzy, gdy Enter coś teraz zrobi.
## Jeden na mapę (dodaje go FloorMap), wspólny dla wszystkich postaci i przedmiotów.

const KEY_TEXT := "ACTION_KEY_ACCEPT"
const PADDING := Vector2(3, 0)
const LAYER_ABOVE_MAP := 11

var _hero: Hero
var _panel: Panel


func _init(hero: Hero) -> void:
	_hero = hero
	z_index = LAYER_ABOVE_MAP
	process_mode = Node.PROCESS_MODE_ALWAYS  # musi się schować także, gdy świat stoi (menu, walka)
	visible = false


func _ready() -> void:
	_panel = UiStyle.make_panel(Rect2())
	add_child(_panel)
	var label := UiStyle.make_label(tr(KEY_TEXT))
	label.position = PADDING
	_panel.add_child(label)
	_panel.size = label.get_minimum_size() + PADDING * 2  # mierzone w drzewie, z właściwą czcionką


func _process(_delta: float) -> void:
	var target := _target()
	visible = target != null
	if target:
		var spot := ActionPromptLayout.position(SpriteBounds.of(target), _panel.size, _hero.facing)
		global_position = target.global_position + spot


## Obiekt przed bohaterem, z którym da się teraz coś zrobić; inaczej null.
func _target() -> Interactable:
	if get_tree().paused or DialogueService.is_playing or Game.changing_map or _hero.is_moving():
		return null
	var context := TalkContext.new(Game.has_flag, Game.is_equipped)
	for target: Interactable in get_tree().get_nodes_in_group("interactables"):
		if target.blocks(_hero.cell + _hero.facing) and target.has_action(context):
			return target
	return null
