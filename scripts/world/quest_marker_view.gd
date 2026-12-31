class_name QuestMarkerView
extends Node2D
## Znacznik nad postacią albo obiektem zmieniający się razem ze stanem gry: znak w dymku (MarkerLook) albo sam
## mrugający błysk nad tym, co można wziąć. Dodaje go Interactable; co pokazać, wynika z rozmów (Talk).

const LAYER_ABOVE_MAP := 10  ## żeby meble i drzewa nie zasłaniały znacznika

var _talk: Talk
var _bounds := Rect2()
var _pickup := false
var _bubble := IconBubble.new()
var _frame := 0
var _time := 0.0


func _init(talk: Talk) -> void:
	_talk = talk
	z_index = LAYER_ABOVE_MAP


func _ready() -> void:
	add_to_group("quest_markers")
	add_child(_bubble)
	Game.flag_set.connect(_on_flag_set)  # połączenia z metodami znikają same, gdy węzeł zniknie
	# Rozmowa może zależeć od założonego przedmiotu; odroczone, bo plecak zgłasza zmianę w połowie zakładania.
	Game.inventory.changed.connect(_update, CONNECT_DEFERRED)
	_update()


func _process(delta: float) -> void:
	_time += delta
	var frame := QuestMarkerArt.frame_at(TalkRule.Marker.PICKUP, _time)
	if frame != _frame:
		_frame = frame
		queue_redraw()


func _draw() -> void:
	if not _pickup:
		return
	var origin := QuestMarkerArt.origin(TalkRule.Marker.PICKUP, _bounds)
	UiStyle.draw_icon(self, QuestMarkerArt.pixels(TalkRule.Marker.PICKUP, _frame), origin, UiStyle.COLOR_HIGHLIGHT)


func _on_flag_set(_flag: String) -> void:
	_update()


func _update() -> void:
	var rule := _talk.pick(TalkContext.new(Game.has_flag, Game.is_equipped))
	var look := MarkerLook.of(rule)
	_pickup = rule != null and rule.marker == TalkRule.Marker.PICKUP
	_bounds = SpriteBounds.of(get_parent())  # grafika mogła się zmienić (pieniek bez siekiery)
	_bubble.visible = look != MarkerLook.Kind.NONE
	if _bubble.visible:
		_bubble.show_icon(IconBubble.Frame.CALM, MarkerLook.ICONS[look])
		_bubble.hops = look in [MarkerLook.Kind.MAIN, MarkerLook.Kind.TURN_IN, MarkerLook.Kind.FIGHT]
		_bubble.position = Vector2(floorf(_bounds.get_center().x), floorf(_bounds.position.y) - QuestMarkerArt.GAP)
	visible = _pickup or _bubble.visible
	_frame = 0
	set_process(_pickup)
	queue_redraw()
