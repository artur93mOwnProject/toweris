class_name FullMapScreen
extends CanvasLayer
## Cała mapa lokacji z nazwą i legendą na przyciemnionym ekranie; zamyka ją M albo Esc.

signal closed

const LAYER := 50
const MAP_BOX := Rect2(22, 38, 288, 192)
const LEGEND := Rect2(344, 38, 116, 100)
const TITLE_Y := 10.0
const DIM := Color(UiStyle.COLOR_OUTLINE, 0.6)
const ICON_X := 14.0
const TEXT_X := 26.0
const FIRST_ROW := 24.0
const ROW := 18.0

var _hud: MinimapHud
var _hero: Hero
var _title_key := ""


func _init(hud: MinimapHud, hero: Hero, map_path: String) -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_hud = hud
	_hero = hero
	_title_key = "MAP_" + map_path.get_file().get_basename().to_upper()


func _ready() -> void:
	var dim := ColorRect.new()
	dim.color = DIM
	dim.size = get_viewport().get_visible_rect().size
	add_child(dim)
	var view := MapView.new(_hud.snapshot, _hero, MAP_BOX.size)
	view.position = MAP_BOX.position + ((MAP_BOX.size - view.size) / 2.0).floor()
	add_child(UiStyle.make_panel(Rect2(view.position, view.size), true))
	add_child(view)
	view.show_marks(_hud.exits, _hud.goals)
	var title := UiStyle.make_label(tr(_title_key), UiStyle.COLOR_TEXT)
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


func _add_legend() -> void:
	var panel := UiStyle.make_panel(LEGEND, true)
	add_child(panel)
	var heading := UiStyle.make_label(tr("MAP_LEGEND"))
	heading.position = Vector2(8, 4)
	panel.add_child(heading)
	var rows := [
		[MapIcons.hero(), MapView.HERO_COLOR, "MAP_YOU"],
		[QuestMarkerArt.pixels(TalkRule.Marker.QUEST), UiStyle.COLOR_HIGHLIGHT, "MAP_GOAL"],
		[MapIcons.way(Vector2i.UP), MapView.WAY_COLOR, "MAP_WAY"],
	]
	var icons := Control.new()
	panel.add_child(icons)
	for i in rows.size():
		var label := UiStyle.make_label(tr(rows[i][2]))
		label.position = Vector2(TEXT_X, FIRST_ROW + i * ROW)
		panel.add_child(label)
	icons.draw.connect(func() -> void:
		for i in rows.size():
			var shape: Array[Vector2i] = rows[i][0]
			var center := Vector2(ICON_X, FIRST_ROW + i * ROW + 7)
			UiStyle.draw_icon(icons, shape, center - Vector2(MapIcons.size_of(shape) / 2), rows[i][1]))
	var hint := UiStyle.make_label(tr("MAP_CLOSE"), UiStyle.COLOR_INK_NARRATION)
	hint.position = Vector2(8, FIRST_ROW + rows.size() * ROW + 2)
	panel.add_child(hint)
