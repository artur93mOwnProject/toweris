class_name DialogueRunner
extends RefCounted
## Przebieg dialogu bez widoku: która kwestia trwa i co robi przycisk potwierdzenia.
## Potwierdzenie w trakcie pisania pokazuje cały tekst, a po napisaniu przechodzi dalej.

signal line_started(line: DialogueLine)
signal finished

var typewriter: Typewriter

var _lines: Array[DialogueLine] = []
var _index := -1


func _init(writer: Typewriter = null) -> void:
	typewriter = writer if writer != null else Typewriter.new()


func start(dialogue: Dialogue) -> void:
	_lines = dialogue.lines.duplicate()
	_index = -1
	_advance()


func is_running() -> bool:
	return _index >= 0 and _index < _lines.size()


func current_line() -> DialogueLine:
	return _lines[_index] if is_running() else null


func update(delta: float) -> void:
	if is_running():
		typewriter.update(delta)


## Reakcja na przycisk: dokończ pisanie albo przejdź do kolejnej kwestii.
func confirm() -> void:
	if not is_running():
		return
	if typewriter.is_done():
		_advance()
	else:
		typewriter.finish()


func _advance() -> void:
	_index += 1
	if not is_running():
		_index = _lines.size()
		finished.emit()
		return
	var line := current_line()
	typewriter.reset(line.message().length())
	line_started.emit(line)
