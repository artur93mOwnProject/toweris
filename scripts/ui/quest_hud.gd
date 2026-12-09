class_name QuestHud
extends CanvasLayer
## Licznik zadań w rogu ekranu (np. „Firewood 1/3”): widoczny, dopóki zadanie jest przyjęte
## i niezebrane. Odświeża się, gdy zmienia się plecak albo flagi fabularne.

const LAYER := 10
const MARGIN := Vector2(6, 6)
const PADDING := Vector2(6, 1)  ## pionowo mało: nad literami jest już miejsce na kreski (LINE_HEIGHT)
const ROW_HEIGHT := UiStyle.LINE_HEIGHT
const WIDTH := 96.0

var _panel: Panel
var _rows: VBoxContainer


func _ready() -> void:
	layer = LAYER
	_panel = UiStyle.make_panel(Rect2(MARGIN, Vector2(WIDTH, ROW_HEIGHT)))
	add_child(_panel)
	_rows = VBoxContainer.new()
	_rows.position = PADDING
	_rows.add_theme_constant_override("separation", 0)
	_panel.add_child(_rows)
	Game.inventory.changed.connect(_refresh)
	Game.flag_set.connect(_on_flag_set)  # połączenia z metodami znikają same, gdy węzeł zniknie
	_refresh()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and _rows:  # zmiana języka w menu
		_refresh()


func _on_flag_set(_flag: String) -> void:
	_refresh()


func _refresh() -> void:
	for row in _rows.get_children():
		row.queue_free()
	var quests := Game.active_quests()
	_panel.visible = not quests.is_empty()
	for quest in quests:
		var text := tr(quest.counter_text) % [quest.progress(Game.inventory), quest.amount]
		_rows.add_child(UiStyle.make_label(text))
	_panel.size = Vector2(WIDTH, quests.size() * ROW_HEIGHT + PADDING.y * 2)
