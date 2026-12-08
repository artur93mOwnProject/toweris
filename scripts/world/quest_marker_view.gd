class_name QuestMarkerView
extends Node2D
## Znacznik zadania nad postacią albo obiektem: podskakuje o całe piksele i zmienia się razem
## ze stanem gry. Dodaje go Interactable; co pokazać, wynika z rozmów (Talk.marker).

const LAYER_ABOVE_MAP := 10  ## żeby meble i drzewa nie zasłaniały znacznika

var _talk: Talk
var _top: float
var _marker := TalkRule.Marker.NONE
var _time := 0.0


func _init(talk: Talk, sprite: Sprite2D) -> void:
	_talk = talk
	_top = QuestMarkerArt.top_of(sprite)
	z_index = LAYER_ABOVE_MAP


func _ready() -> void:
	Game.flag_set.connect(_on_flag_set)  # połączenia z metodami znikają same, gdy węzeł zniknie
	Game.inventory.changed.connect(_update)  # rozmowa może zależeć od założonego przedmiotu
	_update()


func _process(delta: float) -> void:
	_time += delta
	position = Vector2(ArrowBob.offset(_time, Vector2i.UP))


func _draw() -> void:
	if _marker == TalkRule.Marker.NONE:
		return
	var origin := QuestMarkerArt.origin(_marker, _top)
	var shape := QuestMarkerArt.pixels(_marker)
	for pixel in QuestMarkerArt.outline(shape):
		draw_rect(Rect2(origin + Vector2(pixel), Vector2.ONE), UiStyle.COLOR_OUTLINE)
	for pixel in shape:
		draw_rect(Rect2(origin + Vector2(pixel), Vector2.ONE), UiStyle.COLOR_HIGHLIGHT)


func _on_flag_set(_flag: String) -> void:
	_update()


func _update() -> void:
	_marker = _talk.marker(TalkContext.new(Game.has_flag, Game.is_equipped))
	visible = _marker != TalkRule.Marker.NONE
	set_process(visible)
	queue_redraw()
