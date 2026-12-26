class_name SpeedBadge
extends Label
## Napis z klawiszem i tempem gry, np. „F ×2” (walka i mapa świata). Przyspieszenie świeci na żółto.

const TEXT := "{speed}  x%d"

var _context: SpeedRule.Context


func _init(context: SpeedRule.Context) -> void:
	_context = context
	add_theme_font_override("font", UiStyle.FONT)
	add_theme_font_size_override("font_size", UiStyle.FONT_SIZE)
	UiStyle.add_outline(self)


func _ready() -> void:
	GameSpeed.changed.connect(refresh)
	Controls.device_changed.connect(refresh)
	refresh()


func refresh() -> void:
	var speed: int = GameSpeed.chosen(_context)
	text = ControlNames.fill(TEXT) % speed
	add_theme_color_override("font_color", UiStyle.COLOR_HIGHLIGHT if speed > SpeedRule.NORMAL_SPEED else UiStyle.COLOR_TEXT)
