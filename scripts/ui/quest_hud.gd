class_name QuestHud
extends CanvasLayer
## Cele zadań w rogu ekranu (np. „Firewood 1/3”, „Odyniec przy źródle”): widoczne, dopóki zadanie
## jest przyjęte i niespełnione. W walce znikają, bo u góry stają komunikaty,
## a w rozmowie, bo zasłaniałyby portret i okno. Odświeża się, gdy zmienia się plecak albo flagi fabularne.

const LAYER := 10
const MARGIN := Vector2(6, 6)
const PADDING := Vector2(6, 1)  ## pionowo mało: nad literami jest już miejsce na kreski (LINE_HEIGHT)
const ROW_HEIGHT := UiStyle.LINE_HEIGHT
const WIDTH := 96.0  ## najmniej tyle; dłuższy cel poszerza okienko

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
	var map := get_parent() as FloorMap
	if map:
		map.battle_started.connect(func(_monster: Monster) -> void: hide())
		map.battle_finished.connect(func(_monster: Monster, _result: Battle.Result) -> void: show())
	DialogueService.started.connect(_on_dialogue_started)
	DialogueService.ended.connect(_on_dialogue_ended)
	_refresh()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and _rows:  # zmiana języka w menu
		_refresh()


func _on_flag_set(_flag: String) -> void:
	_refresh()


func _on_dialogue_started(_dialogue: Dialogue) -> void:
	_panel.hide()


func _on_dialogue_ended(_dialogue: Dialogue) -> void:
	_refresh()


func _refresh() -> void:
	for row in _rows.get_children():
		row.queue_free()
	var lines := Game.quest_lines()
	_panel.visible = not lines.is_empty() and not DialogueService.is_playing
	var width := WIDTH
	for line in lines:
		var label := UiStyle.make_label(line)
		_rows.add_child(label)
		width = maxf(width, label.get_minimum_size().x + PADDING.x * 2)
	_panel.size = Vector2(width, lines.size() * ROW_HEIGHT + PADDING.y * 2)
