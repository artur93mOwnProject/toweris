class_name WindowMode
extends RefCounted
## Gra w oknie albo na pełnym ekranie. Wybór pamięta się osobno, bo system zmienia tryb okna z opóźnieniem.

static var _fullscreen := false


static func is_fullscreen() -> bool:
	return _fullscreen


static func set_fullscreen(on: bool) -> void:
	if on == _fullscreen:
		return
	_fullscreen = on
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)
