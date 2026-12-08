class_name QuestMarkerView
extends Node2D
## Znacznik nad postacią albo obiektem („!” i „?” podskakują, błysk mruga) zmieniający się razem
## ze stanem gry. Dodaje go Interactable; co pokazać, wynika z rozmów (Talk.marker).

const LAYER_ABOVE_MAP := 10  ## żeby meble i drzewa nie zasłaniały znacznika

var _talk: Talk
var _bounds := Rect2()
var _marker := TalkRule.Marker.NONE
var _frame := 0
var _time := 0.0


func _init(talk: Talk) -> void:
	_talk = talk
	z_index = LAYER_ABOVE_MAP


func _ready() -> void:
	Game.flag_set.connect(_on_flag_set)  # połączenia z metodami znikają same, gdy węzeł zniknie
	# Rozmowa może zależeć od założonego przedmiotu; odroczone, bo plecak zgłasza zmianę w połowie zakładania.
	Game.inventory.changed.connect(_update, CONNECT_DEFERRED)
	_update()


func _process(delta: float) -> void:
	_time += delta
	if _marker != TalkRule.Marker.PICKUP:
		position = Vector2(ArrowBob.offset(_time, Vector2i.UP))
		return
	position = Vector2.ZERO
	var frame := QuestMarkerArt.frame_at(_marker, _time)
	if frame != _frame:
		_frame = frame
		queue_redraw()


func _draw() -> void:
	if _marker == TalkRule.Marker.NONE:
		return
	var origin := QuestMarkerArt.origin(_marker, _bounds)
	var shape := QuestMarkerArt.pixels(_marker, _frame)
	for pixel in QuestMarkerArt.outline(shape):
		draw_rect(Rect2(origin + Vector2(pixel), Vector2.ONE), UiStyle.COLOR_OUTLINE)
	for pixel in shape:
		draw_rect(Rect2(origin + Vector2(pixel), Vector2.ONE), UiStyle.COLOR_HIGHLIGHT)


func _on_flag_set(_flag: String) -> void:
	_update()


func _update() -> void:
	_marker = _talk.marker(TalkContext.new(Game.has_flag, Game.is_equipped))
	_frame = 0
	_bounds = SpriteBounds.of(get_parent())  # grafika mogła się zmienić (pieniek bez siekiery)
	visible = _marker != TalkRule.Marker.NONE
	set_process(visible)
	queue_redraw()
