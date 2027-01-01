class_name MapPage
extends MenuPage
## Zakładka Mapa: cała lokacja (obraz, cel, przejścia) na karcie z nazwą, legenda i bieżące cele.

const MAP_CARD := Rect2(10, 2, 318, 210)
const MAP_BOX := Rect2(13, 27, 312, 182)  ## pod wstążką z nazwą
const LEGEND := Rect2(336, 2, 118, 84)
const GOALS := Rect2(336, 92, 118, 120)
const MAP_TINT := Color("2f7a4a")  ## jak wstążka zakładki
const GOAL_TINT := Color("c98a1a")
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
	_add_card(MAP_CARD, tr("MAP_" + _map.scene_file_path.get_file().get_basename().to_upper()), MAP_TINT)
	add_child(UiStyle.make_border(Rect2(view.position, view.size)))
	add_child(view)
	_add_legend()
	var goal_lines := Game.quest_lines()
	if not goal_lines.is_empty():
		_add_card(GOALS, tr("MAP_GOALS"), GOAL_TINT, "\n".join(goal_lines))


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


func _add_card(rect: Rect2, title: String, tint: Color, text := "") -> DetailCard:
	var card := DetailCard.new(rect, DetailCard.Layout.SLIM)
	card.show_entry(null, title, "", tint, text)
	add_child(card)
	return card


func _add_legend() -> void:
	var panel := _add_card(LEGEND, tr("MAP_LEGEND"), MAP_TINT)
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
