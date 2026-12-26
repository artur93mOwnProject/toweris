class_name MapPage
extends MenuPage
## Zakładka Mapa: cała lokacja (obraz, cel, przejścia) z nazwą i legendą.

const MAP_BOX := Rect2(14, 22, 312, 188)
const LEGEND := Rect2(336, 18, 116, 84)
const TITLE_Y := 2.0
const ICON_X := 20.0  ## środek kolumny znaków
const ICON_GAP := 12.0  ## odstęp środków, gdy w wierszu jest kilka znaków
const TEXT_X := 44.0
const FIRST_ROW := 24.0
const ROW := UiStyle.LINE_HEIGHT
const ICON_DROP := 10.0  ## środek znaku na wysokości środka wielkich liter w wierszu

var _map: Node
var _ground: TileMapLayer
var _hero_cell: Vector2i


func _init(map: Node, ground: TileMapLayer, hero_cell: Vector2i) -> void:
	_map = map
	_ground = ground
	_hero_cell = hero_cell


func _ready() -> void:
	var snapshot := MapSnapshot.new(_map, _ground)
	add_child(snapshot)
	var goals := GoalFinder.find(_map.scene_file_path, MapAtlas.info, TalkContext.new(Game.has_flag, Game.is_equipped))
	for goal in goals:
		goal.follow(_whereabouts())
	var view := MapView.new(snapshot, _hero_cell, _ways(), goals, MAP_BOX.size, _cloud_cover())
	view.position = MAP_BOX.position + ((MAP_BOX.size - view.size) / 2.0).floor()
	add_child(UiStyle.make_border(Rect2(view.position, view.size)))
	add_child(view)
	var title := UiStyle.make_label(tr("MAP_" + _map.scene_file_path.get_file().get_basename().to_upper()))
	title.position = Vector2(MAP_BOX.position.x, TITLE_Y)
	title.size.x = MAP_BOX.size.x
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)
	_add_legend()


func hint() -> String:
	return ControlNames.fill(tr("MENU_HINT_MAP"))


## Chmury mapy świata; zwykłe mapy widać całe.
func _cloud_cover() -> Texture2D:
	var hud := _map.get_node_or_null("WorldHud") as WorldHud
	return hud.cover_texture() if hud else null


## Gdzie są teraz mieszkańcy, którzy chodzą po mapie.
func _whereabouts() -> Dictionary[Talk, Vector2i]:
	var places: Dictionary[Talk, Vector2i] = {}
	for person: Interactable in get_tree().get_nodes_in_group("interactables"):
		if person is Townsperson and person.talk != null:
			places[person.talk] = person.cell
	return places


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
				var center := Vector2(x, FIRST_ROW + i * ROW + ICON_DROP)
				UiStyle.draw_icon(icons, shape, (center - Vector2(MapIcons.size_of(shape) / 2)).floor(), rows[i][1]))
