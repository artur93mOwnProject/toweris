class_name WorldHud
extends CanvasLayer
## Prawy górny róg na mapie świata: minimapa z bohaterem, stan losowych walk (klawisz B) i tempo marszu
## (klawisz F). Dziecko mapy świata; znika, gdy świat stoi (walka, dialog, menu).

const LAYER := 10
const ACTION := "toggle_battles"
const MARGIN := 8.0
const PICTURE := preload("res://assets/world/world_mini.png")  ## świat z malowanego obrazu (tools/art/worldpaint/minimap.py)
const FRAME_INSET := Vector2(13, 12)  ## róg ekranu – minimapa: rama z pąkami wystaje poza obraz
const LINE := UiStyle.LINE_HEIGHT - 2.0
const LABEL_WIDTH := 140.0
const BLINK := 0.4  ## sekund: znacznik bohatera miga, żeby go łatwo znaleźć
const MARK := Vector2.ONE * 3.0

## Kratka Hanataki: widać ją zawsze, nawet w nieodkrytej krainie.
@export var landmark := Vector2i.ZERO

var _open: Image  # maska odkrytych krain
var _cover: ImageTexture  # powstaje dopiero przy otwarciu zakładki Mapa
var _hero: Hero
var _marks: Control
var _battles: Label
var _time := 0.0


func _ready() -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	var map := get_parent()
	_hero = map.get_node("Hero")
	_build.call_deferred(map)  # po ustawieniu bohatera, który właśnie przyszedł na mapę


func _process(delta: float) -> void:
	visible = not get_tree().paused
	if _marks:
		_time = fmod(_time + SpeedRule.real_delta(delta), BLINK * 2.0)
		_marks.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(ACTION) and visible:
		Game.random_battles = not Game.random_battles
		get_viewport().set_input_as_handled()
		_refresh_battles()
		SaveService.save_settings()


## Chmury nad nieodkrytymi krainami, także dla zakładki Mapa.
func cover_texture() -> Texture2D:
	if _cover == null:
		_cover = ImageTexture.create_from_image(WorldClouds.cover(_open, WorldClouds.BANK.get_image()))
	return _cover


func _build(map: Node) -> void:
	var chart := WorldChart.from_layers(map.get_node("Ground"), map.get_node("Obstacles"))
	for cell in Game.world_visits:
		chart.discover(cell)
	if not chart.is_discovered(_hero.cell):
		Game.world_visits.append(_hero.cell)
		chart.discover(_hero.cell)
	_open = chart.reveal_mask(landmark)
	var picture := TextureRect.new()
	picture.texture = PICTURE
	picture.size = PICTURE.get_size()
	picture.position = Vector2(get_viewport().get_visible_rect().size.x - FRAME_INSET.x - picture.size.x, FRAME_INSET.y)
	add_child(UiStyle.make_panel(Rect2(picture.position, picture.size), true))
	add_child(picture)
	var clouds := TextureRect.new()
	clouds.texture = ImageTexture.create_from_image(WorldClouds.cover(_open, WorldClouds.MINI_BANK.get_image()))
	picture.add_child(clouds)
	_marks = Control.new()
	_marks.draw.connect(_draw_marks)
	picture.add_child(_marks)
	_battles = UiStyle.make_label("")
	_add_line(_battles, picture.position.y + picture.size.y + FRAME_INSET.y - 4.0)
	_refresh_battles()
	Controls.device_changed.connect(_refresh_battles)
	visibility_changed.connect(_refresh_battles)  # wyłącznik mógł się zmienić w menu System
	_add_line(SpeedBadge.new(SpeedRule.Context.TRAVEL), _battles.position.y + LINE)


func _add_line(label: Label, y: float) -> void:
	UiStyle.add_outline(label)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label.position = Vector2(get_viewport().get_visible_rect().size.x - MARGIN - LABEL_WIDTH, y)
	add_child(label)
	label.size.x = LABEL_WIDTH


func _refresh_battles() -> void:
	_battles.text = ControlNames.fill(tr("HUD_BATTLES")) % (tr("SYSTEM_ON") if Game.random_battles else tr("SYSTEM_OFF"))
	_battles.add_theme_color_override("font_color", UiStyle.COLOR_TEXT if Game.random_battles else UiStyle.COLOR_HIGHLIGHT)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and _battles:
		_refresh_battles()


func _draw_marks() -> void:
	for exit: MapExit in get_tree().get_nodes_in_group("map_exits"):
		if not exit.target_map.is_empty():
			WorldMarks.draw(_marks, WorldMarks.for_map(exit.target_map), Vector2(WorldChart.mini_point(exit.cell)))
	if _time < BLINK:
		_draw_mark(_hero.cell, Color.WHITE)


func _draw_mark(cell: Vector2i, color: Color) -> void:
	var corner := Vector2(WorldChart.mini_point(cell)) - (MARK / 2.0).floor()
	_marks.draw_rect(Rect2(corner - Vector2.ONE, MARK + Vector2.ONE * 2.0), UiStyle.COLOR_OUTLINE)
	_marks.draw_rect(Rect2(corner, MARK), color)
