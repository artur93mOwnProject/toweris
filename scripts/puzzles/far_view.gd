class_name FarView
extends Node
## Kamera zagadki: gdy lustro albo zastawka otwiera przejście poza ekranem, świat staje, kamera jedzie tam
## na chwilę i wraca. Mapa bez tego węzła (np. pierwszy poziom sztolni) zostaje bez przejazdów.

const GROUP := "far_views"
const LOOK_TIME := 1.1  ## jak długo kamera stoi przy otwartym przejściu
const MARGIN := 24.0  ## przy samym brzegu ekranu zmianę też słabo widać

var _looking := false


func _ready() -> void:
	add_to_group(GROUP)


## Zmiana na `footprint` (kratki względem obiektu). Zwraca, ile sekund ma poczekać animacja, żeby kamera zdążyła.
## Pokazuje tylko otwarcia (`opened`) i tylko pierwsze z kilku naraz.
static func show_change(node: Node2D, footprint: Rect2, opened: bool) -> float:
	var view := node.get_tree().get_first_node_in_group(GROUP) as FarView
	if view == null or not opened:
		return 0.0
	var middle := (footprint.position + (footprint.size - Vector2.ONE) / 2.0) * Grid.TILE_SIZE
	return view._show(node.global_position + middle)


## Czy kamera właśnie jest w drodze.
static func is_looking(tree: SceneTree) -> bool:
	var view := tree.get_first_node_in_group(GROUP) as FarView
	return view != null and view._looking


func _show(point: Vector2) -> float:
	var camera := get_viewport().get_camera_2d()
	if camera == null or _is_seen(point):
		return 0.0
	if not _looking:
		_travel(camera, point)
	return CameraDirector.MOVE_TIME


func _is_seen(point: Vector2) -> bool:
	var screen := get_viewport().get_visible_rect()
	return screen.grow(-MARGIN).has_point(get_viewport().get_canvas_transform() * point)


func _travel(camera: Camera2D, point: Vector2) -> void:
	_looking = true
	var director := CameraDirector.new(camera)
	var home := camera.get_screen_center_position()
	var was_paused := get_tree().paused  # zmiana mogła przyjść ze scenki, która sama trzyma świat
	get_tree().paused = true
	director.hold()
	camera.global_position = home  # przy brzegu mapy środek ekranu to nie bohater
	await director.move_to(_inside_limits(camera, point))
	await get_tree().create_timer(LOOK_TIME).timeout
	await director.move_to(home)
	director.release()
	get_tree().paused = was_paused
	_looking = false


## Najbliższy środek ekranu, przy którym nie widać nic poza mapą (tam kamera i tak nie dojedzie).
func _inside_limits(camera: Camera2D, point: Vector2) -> Vector2:
	var half := get_viewport().get_visible_rect().size / 2.0
	var low := Vector2(camera.limit_left, camera.limit_top) + half
	var high := Vector2(camera.limit_right, camera.limit_bottom) - half
	return point.clamp(low, high.max(low))
