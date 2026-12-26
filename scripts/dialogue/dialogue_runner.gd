class_name DialogueRunner
extends RefCounted
## Przebieg dialogu bez widoku: która kwestia trwa i co robi przycisk potwierdzenia.
## Potwierdzenie w trakcie pisania pokazuje cały tekst, a po napisaniu przechodzi dalej.

signal line_started(line: DialogueLine)
signal choices_offered(choices: Array[DialogueChoice])
signal chosen(choice: DialogueChoice)
signal finished

var typewriter: Typewriter

var _lines: Array[DialogueLine] = []
var _index := -1
var _choices: Array[DialogueChoice] = []
var _choosing := false


func _init(writer: Typewriter = null) -> void:
	typewriter = writer if writer != null else Typewriter.new()


func start(dialogue: Dialogue) -> void:
	_lines = dialogue.lines.duplicate()
	_choices = dialogue.choices.duplicate()
	_choosing = false
	_index = -1
	_advance()


func is_running() -> bool:
	return _index >= 0 and _index < _lines.size()


## Czy rozmowa czeka na odpowiedź gracza (`choose`); potwierdzenie niczego wtedy nie przewija.
func is_choosing() -> bool:
	return _choosing


## Gracz wybrał odpowiedź: rozmowa toczy się dalej jej kwestiami albo się kończy.
func choose(index: int) -> void:
	if not _choosing:
		return
	var choice := _choices[index]
	_choosing = false
	chosen.emit(choice)
	if choice.reply:
		start(choice.reply)
	else:
		_finish()


func current_line() -> DialogueLine:
	return _lines[_index] if is_running() else null


func update(delta: float) -> void:
	if is_running():
		typewriter.update(delta)


## Reakcja na przycisk: dokończ pisanie albo przejdź do kolejnej kwestii.
func confirm() -> void:
	if not is_running() or _choosing:
		return
	if typewriter.is_done():
		_advance()
	else:
		typewriter.finish()


func _advance() -> void:
	if _index == _lines.size() - 1 and not _choices.is_empty():
		_choosing = true  # ostatnia kwestia (pytanie) zostaje na ekranie
		choices_offered.emit(_choices)
		return
	_index += 1
	if not is_running():
		_finish()
		return
	var line := current_line()
	typewriter.reset(line.message().length())
	line_started.emit(line)


func _finish() -> void:
	_index = _lines.size()
	finished.emit()
