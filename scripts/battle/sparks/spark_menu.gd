class_name SparkMenu
extends Control
## Wybór miejsca dla iskry: bohater, boss albo korzeń. Wynik: `picked` z numerem miejsca albo -1 (powrót).

signal picked(index: int)

const CANCELLED := -1
const SPOT := Vector2(8, 172)

var _list: ChoiceList
var _allowed: Array[bool] = []


func open(texts: PackedStringArray, allowed: Array[bool]) -> void:
	_allowed = allowed
	_list = ChoiceList.new(texts)
	_list.position = SPOT
	add_child(_list)


func _unhandled_input(event: InputEvent) -> void:
	if _list == null:
		return
	var step := MenuCursor.step_from(event)
	if step != 0:
		_list.move(step)
	elif event.is_action_pressed("ui_accept"):
		if _allowed[_list.index()]:
			_close(_list.index())
		else:
			Sound.play(&"block")
			get_viewport().set_input_as_handled()
			return
	elif event.is_action_pressed("ui_cancel"):
		_close(CANCELLED)
	else:
		return
	Sound.menu(event)
	get_viewport().set_input_as_handled()


func _close(index: int) -> void:
	_list.queue_free()
	_list = null
	picked.emit(index)
