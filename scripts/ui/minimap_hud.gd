class_name MinimapHud
extends CanvasLayer
## Mała mapa w prawym górnym rogu. Znika razem z pauzą (walka, menu, plansza rozdziału).
## Klawisz „map” zgłasza prośbę o całą mapę (otwiera ją FloorMap).

signal full_map_requested

const LAYER := 10
const BOX := Vector2(96, 64)
const MARGIN := 6.0

var snapshot: MapSnapshot
var exits: Array[Rect2i] = []
var goals: Array[MapGoal] = []

var _hero: Hero
var _map_path := ""
var _view: MapView


func _init(map: Node, ground: TileMapLayer, hero: Hero) -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_hero = hero
	_map_path = map.scene_file_path
	snapshot = MapSnapshot.new(map, ground)


func _ready() -> void:
	add_child(snapshot)
	_view = MapView.new(snapshot, _hero, BOX)
	var position := Vector2(get_viewport().get_visible_rect().size.x - _view.size.x - MARGIN, MARGIN)
	var border := Vector2.ONE * UiStyle.BORDER_WIDTH
	add_child(UiStyle.make_panel(Rect2(position - border, _view.size + border * 2)))
	_view.position = position
	add_child(_view)
	Game.flag_set.connect(_on_flag_set)  # połączenia z metodami znikają same, gdy węzeł zniknie
	# Cel może zależeć od założonego przedmiotu; odroczone, bo plecak zgłasza zmianę w połowie zakładania.
	Game.inventory.changed.connect(_refresh_marks, CONNECT_DEFERRED)
	_refresh_marks()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED:
		visible = false
	elif what == NOTIFICATION_UNPAUSED:
		visible = true


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("map"):
		get_viewport().set_input_as_handled()
		full_map_requested.emit()


func _on_flag_set(_flag: String) -> void:
	snapshot.refresh.call_deferred()  # obiekt mógł zniknąć albo zmienić wygląd
	_refresh_marks.call_deferred()


func _refresh_marks() -> void:
	exits.clear()
	for exit in MapAtlas.info(_map_path).exits:
		if not exit.target.is_empty():
			exits.append(exit.cells)
	goals = GoalFinder.find(_map_path, MapAtlas.info, TalkContext.new(Game.has_flag, Game.is_equipped))
	_view.show_marks(exits, goals)
