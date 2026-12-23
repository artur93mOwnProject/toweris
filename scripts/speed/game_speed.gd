extends Node
## Autoload „GameSpeed”: jedyne miejsce, które zmienia Engine.time_scale. Co klatkę ustala, co się dzieje
## (walka, marsz po mapie świata, reszta) i nadaje tempo wybrane przez gracza (SpeedRule).
## Klawisz F przełącza tempo tego, co właśnie trwa. Wybór zostaje w ustawieniach gracza.

signal changed

const ACTION := "speed"
const BATTLES_GROUP := "battles"

var _rule := SpeedRule.new()
var _context := SpeedRule.Context.NORMAL


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _exit_tree() -> void:
	Engine.time_scale = SpeedRule.NORMAL_SPEED


func _process(_delta: float) -> void:
	_context = _current_context()
	Engine.time_scale = _rule.speed(_context)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(ACTION) and SpeedRule.can_change(_current_context()):
		_rule.cycle(_current_context())
		get_viewport().set_input_as_handled()
		changed.emit()
		SaveService.save_settings()


## Tempo wybrane dla walki albo marszu (do pokazania na ekranie).
func chosen(context: SpeedRule.Context) -> int:
	return _rule.speed(context)


## Tempo z ustawień gracza.
func choose(context: SpeedRule.Context, value: int) -> void:
	_rule.choose(context, value)
	changed.emit()


func _current_context() -> SpeedRule.Context:
	var tree := get_tree()
	return SpeedRule.context_of(DialogueService.is_playing, Game.changing_map,
			tree.get_node_count_in_group(BATTLES_GROUP) > 0, tree.paused,
			tree.get_node_count_in_group(RandomEncounters.GROUP) > 0)
