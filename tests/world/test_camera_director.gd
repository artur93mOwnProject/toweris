extends TestCase
## Testy kamery scenek: granice mapy, trzęsienie o stałej sile, odczepienie od bohatera i powrót pod niego.

var _hero: Node2D
var _camera: Camera2D


func before_each() -> void:
	_hero = Node2D.new()
	_hero.position = Vector2(100, 50)
	_camera = Camera2D.new()
	_hero.add_child(_camera)
	(Engine.get_main_loop() as SceneTree).root.add_child(_hero)


func after_each() -> void:
	_hero.free()


func test_map_rect_comes_from_camera_limits() -> void:
	_camera.limit_left = 0
	_camera.limit_top = 16
	_camera.limit_right = 640
	_camera.limit_bottom = 416
	assert_eq(CameraDirector.new(_camera).map_rect(), Rect2(0, 16, 640, 400))


func test_without_camera_map_has_no_edges_and_nothing_breaks() -> void:
	var director := CameraDirector.new(null)
	assert_eq(director.map_rect(), CameraDirector.NO_LIMITS)
	director.hold()
	director.release()
	director.shake(CameraDirector.rumble(3, 4), 0.05)  # bez kamery nic się nie dzieje


func test_hold_detaches_camera_where_it_stands() -> void:
	var director := CameraDirector.new(_camera)
	director.hold()
	assert_true(_camera.top_level, "kamera nie idzie za bohaterem")
	assert_eq(_camera.global_position, Vector2(100, 50), "i nie skacze w miejscu odczepienia")
	assert_eq(_camera.process_mode, Node.PROCESS_MODE_ALWAYS, "działa mimo pauzy świata")


func test_release_puts_camera_back_on_hero() -> void:
	_camera.process_mode = Node.PROCESS_MODE_PAUSABLE
	var director := CameraDirector.new(_camera)
	director.hold()
	_camera.global_position = Vector2(300, 200)
	_camera.offset = Vector2(2, 0)
	director.release()
	assert_false(_camera.top_level)
	assert_eq(_camera.global_position, Vector2(100, 50), "z powrotem nad bohaterem")
	assert_eq(_camera.offset, Vector2.ZERO, "bez resztek wstrząsu")
	assert_eq(_camera.process_mode, Node.PROCESS_MODE_PAUSABLE, "tryb jak przed scenką")


func test_rumble_swings_side_to_side_and_settles() -> void:
	assert_eq(CameraDirector.rumble(3, 4),
		[Vector2i(3, 0), Vector2i(-3, 0), Vector2i(3, 0), Vector2i(-3, 0), Vector2i.ZERO] as Array[Vector2i])


func test_release_stops_unfinished_move() -> void:
	var director := CameraDirector.new(_camera)
	director.hold()
	director.move_to(Vector2(400, 300))  # bez await: przejazd jeszcze trwa
	director.release()
	assert_false(director.is_moving(), "przejazd nie ciągnie kamery dalej po powrocie pod bohatera")


func test_shake_and_release_keep_camera_own_offset() -> void:
	_camera.offset = Vector2(0, -8)
	var director := CameraDirector.new(_camera)
	director.hold()
	director.shake(CameraDirector.rumble(3, 2), 0.05)  # bez await: wstrząs przerwany powrotem
	director.release()
	assert_eq(_camera.offset, Vector2(0, -8), "po scence ekran jak przed nią")
	assert_false(director.is_moving())
