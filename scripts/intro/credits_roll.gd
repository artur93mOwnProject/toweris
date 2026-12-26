class_name CreditsRoll
extends RefCounted
## Ruch napisów końcowych bez widoku: tekst wjeżdża od dołu i kończy, gdy cały wyjedzie górą.

signal finished

const SPEED := 26.0  ## piksele na sekundę
const FAST := 5.0  ## tyle razy szybciej, gdy gracz trzyma Enter

var _travelled := 0.0
var _view_height: float
var _text_height: float
var _finished := false


func _init(view_height: float, text_height: float) -> void:
	_view_height = view_height
	_text_height = text_height


func update(delta: float, fast := false) -> void:
	if _finished:
		return
	_travelled += delta * SPEED * (FAST if fast else 1.0)
	if _travelled >= _view_height + _text_height:
		skip()


## Górny brzeg tekstu na ekranie, w całych pikselach.
func top() -> float:
	return roundf(_view_height - _travelled)


func is_finished() -> bool:
	return _finished


func skip() -> void:
	if not _finished:
		_finished = true
		finished.emit()
