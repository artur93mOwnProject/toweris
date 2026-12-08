class_name FullMapScreen
extends CanvasLayer
## Cała mapa lokacji (obraz, cel, przejścia) z nazwą i legendą na przyciemnionym ekranie; zamyka ją M albo Esc.

signal closed

const LAYER := 50
const MAP_BOX := Rect2(22, 38, 288, 192)
const LEGEND := Rect2(344, 38, 116, 100)
const TITLE_Y := 10.0
const DIM := Color(UiStyle.COLOR_OUTLINE, 0.6)
const ICON_X := 22.0  ## środek kolumny znaków
const ICON_GAP := 12.0  ## odstęp środków, gdy w wierszu jest kilka znaków
const TEXT_X := 42.0
const FIRST_ROW := 24.0
const ROW := 18.0

var _map: Node
var _ground: TileMapLayer
var _hero: Hero


func _init(map: Node, ground: TileMapLayer, hero: Hero) -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_map = map
	_ground = ground
	_hero = hero


func _ready() -> void:
	var dim := ColorRect.new()
	dim.color = DIM
	dim.size = get_viewport().get_visible_rect().size
	add_child(dim)
	var snapshot := MapSnapshot.new(_map, _ground)
	add_child(snapshot)
	var goals := GoalFinder.find(_map.scene_file_path, MapAtlas.info, TalkContext.new(Game.has_flag, Game.is_equipped))
	var view := MapView.new(snapshot, _hero.cell, _ways(), goals, MAP_BOX.size)
	view.position = MAP_BOX.position + ((MAP_BOX.size - view.size) / 2.0).floor()
	add_child(UiStyle.make_border(Rect2(view.position, view.size)))
	add_child(view)
	var title := UiStyle.make_label(tr("MAP_" + _map.scene_file_path.get_file().get_basename().to_upper()), UiStyle.COLOR_TEXT)
	UiStyle.add_outline(title)
	title.position = Vector2(MAP_BOX.position.x, TITLE_Y)
	title.size.x = MAP_BOX.size.x
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)
	_add_legend()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("map") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		closed.emit()
		queue_free()


## Kratki przejść, które dokądś prowadzą.
func _ways() -> Array[Rect2i]:
	var ways: Array[Rect2i] = []
	for exit in MapAtlas.info(_map.scene_file_path).exits:
		if not exit.target.is_empty():
			ways.append(exit.cells)
	return ways


func _add_legend() -> void:
	var panel := UiStyle.make_panel(LEGEND)
	add_child(panel)
	var heading := UiStyle.make_label(tr("MAP_LEGEND"))
	heading.position = Vector2(8, 4)
	panel.add_child(heading)
	var rows := [
		[[MapIcons.hero()], MapView.HERO_COLOR, "MAP_YOU"],
		[[QuestMarkerArt.pixels(TalkRule.Marker.QUEST), QuestMarkerArt.pixels(TalkRule.Marker.TURN_IN),
				QuestMarkerArt.pixels(TalkRule.Marker.PICKUP)],
				UiStyle.COLOR_HIGHLIGHT, "MAP_GOAL"],
		[[MapIcons.way(Vector2i.UP)], MapView.WAY_COLOR, "MAP_WAY"],
	]
	var icons := Control.new()
	panel.add_child(icons)
	for i in rows.size():
		var label := UiStyle.make_label(tr(rows[i][2]))
		label.position = Vector2(TEXT_X, FIRST_ROW + i * ROW)
		panel.add_child(label)
	icons.draw.connect(func() -> void:
		for i in rows.size():
			var shapes: Array = rows[i][0]
			for j in shapes.size():
				var shape: Array[Vector2i] = shapes[j]
				var x := ICON_X + (j - (shapes.size() - 1) / 2.0) * ICON_GAP
				var center := Vector2(x, FIRST_ROW + i * ROW + 7)
				UiStyle.draw_icon(icons, shape, (center - Vector2(MapIcons.size_of(shape) / 2)).floor(), rows[i][1]))
	var hint := UiStyle.make_label(tr("MAP_CLOSE"), UiStyle.COLOR_INK_NARRATION)
	hint.position = Vector2(8, FIRST_ROW + rows.size() * ROW + 2)
	panel.add_child(hint)
