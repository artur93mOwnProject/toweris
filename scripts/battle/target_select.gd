class_name TargetSelect
extends Node
## Wybór celu ciosu na ekranie: strzałki przesuwają kursor (TargetPicker) po znacznikach potworów
## (BattlerTag) z nazwami i paskami HP, Enter potwierdza, Esc rezygnuje. Wynik: sygnał `picked` (null = powrót do kwiatu).

signal picked(target: Battler)

var _picker: TargetPicker
var _tags := {}  # Battler -> BattlerTag


func _ready() -> void:
	set_process_unhandled_input(false)


## Zaczyna wybór kursorem `picker`; `tags` to znaczniki potworów, na których widać wskazany cel,
## `hints` odkryte słabości i odporności na żywioł ciosu (Battler -> Element.Affinity).
func open(picker: TargetPicker, tags: Dictionary, hints := {}) -> void:
	_picker = picker
	_tags = tags
	for b: Battler in _tags:
		_tags[b].show_details(true, hints.get(b, Element.Affinity.NORMAL))
	_mark()
	set_process_unhandled_input(true)


func _unhandled_input(event: InputEvent) -> void:
	var step := MenuCursor.step_from(event)
	if step != 0:
		_picker.move(step)
		_mark()
	elif event.is_action_pressed("ui_accept"):
		_finish(_picker.current())
	elif event.is_action_pressed("ui_cancel"):
		_finish(null)
	else:
		return
	Sound.menu(event)
	get_viewport().set_input_as_handled()


func _mark() -> void:
	for b: Battler in _tags:
		_tags[b].set_targeted(b == _picker.current())


func _finish(target: Battler) -> void:
	set_process_unhandled_input(false)
	for tag: BattlerTag in _tags.values():
		tag.set_targeted(false)
		tag.show_details(false)
	picked.emit(target)
