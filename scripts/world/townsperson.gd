class_name Townsperson
extends Interactable
## Mieszkaniec, który żyje własnym życiem: chodzi między przystankami (StrollPlan) albo stoi i rozgląda się.
## Blokuje tylko kratkę, na której stoi. Zagadnięty (ma `talk`) odwraca się do bohatera i czeka do końca rozmowy.
## Postacie dające zadania stoją w miejscu (bez `stops`), żeby znacznik celu zawsze je wskazywał.
## Klatki jak u bohatera: idle_south, walk_south... (data/sprites/npc_*_frames.tres).

const RETRY_TIME := 0.4  ## co tyle sekund próbuje przejść, gdy ktoś stoi na drodze
const AFTER_TALK := 1.2

@export var frames: SpriteFrames
@export var stops: Array[Vector2i] = []  ## kratki trasy; pusta = stoi w miejscu
@export var looks: Array[Vector2i] = []  ## dokąd patrzy: na kolejnych przystankach albo, stojąc, po kolei co chwilę
@export var step_time := 0.34
@export var stay_min := 1.5  ## postój na przystanku (sekundy)
@export var stay_max := 5.0
@export_group("Fabuła")
@export var appears_with := ""  ## jest na mapie dopiero od tej flagi (sprawdzane przy wejściu na mapę)
@export var leaves_with := ""  ## od tej flagi już go nie ma
@export var moves_with := ""  ## od tej flagi stoi na `moves_to` (przejście na oczach gracza: PlaceSwap)
@export var moves_to := Vector2i.ZERO

var facing := Vector2i.DOWN
var staged := false  ## prowadzi go scenka (set_staged), nie własny rytm dnia

var _plan: StrollPlan
var _walk: WalkCycle
var _walls := {}  # kratki, na które nie wejdzie: domy, sprzęty, przejścia
var _moving := false
var _pause := 0.0
var _look := 0

@onready var _sprite: Sprite2D = $Sprite
@onready var _ground: TileMapLayer = get_parent().get_node_or_null("Ground")
@onready var _obstacles: TileMapLayer = get_parent().get_node_or_null("Obstacles")


func _ready() -> void:
	super()
	if not FlagGate.new(appears_with, leaves_with).is_open(Game.has_flag):
		_remove()
		return
	add_to_group("townspeople")
	if not moves_with.is_empty() and Game.has_flag(moves_with):
		place_at(moves_to)
	_plan = StrollPlan.new(stops)
	_walk = WalkCycle.new(frames.get_frame_count(Hero.WALK + "south"))
	_pause = randf_range(0.0, stay_max)  # nie wszyscy ruszają naraz
	face(looks[0] if not looks.is_empty() else Vector2i.DOWN)


func face(direction: Vector2i) -> void:
	facing = direction
	if not _moving:
		_sprite.texture = frames.get_frame_texture(Hero.IDLE + Hero.DIRECTION_NAMES[facing], 0)


func place_at(c: Vector2i) -> void:
	cell = c
	position = Grid.to_position(c)


func attend(from: Vector2i) -> void:
	_pause = AFTER_TALK
	var gap := from - cell
	face(Vector2i(signi(gap.x), 0) if absi(gap.x) >= absi(gap.y) else Vector2i(0, signi(gap.y)))


func _process(delta: float) -> void:
	if staged or _moving or DialogueService.is_playing or Game.changing_map:
		return
	_pause -= delta
	if _pause > 0.0:
		return
	if not _plan.walks():
		_glance()
		return
	if _plan.has_arrived(cell):
		_plan.choose_next()
	if _walls.is_empty():
		_walls = walls(get_tree().get_nodes_in_group("blockers"))
	var direction := _plan.next_step(cell, _can_walk, _is_free)
	if direction == Vector2i.ZERO:
		_pause = RETRY_TIME
		face(facing)
	else:
		_step(direction)


## Scenka przejmuje postać (`on`): chodzi tylko tam, gdzie każe go_to, także w pauzie świata.
func set_staged(on: bool) -> void:
	staged = on
	process_mode = Node.PROCESS_MODE_ALWAYS if on else Node.PROCESS_MODE_PAUSABLE


## Idzie najkrótszą drogą na kratkę `target`, omijając ludzi; gdy się nie da, przechodzi obok nich.
## `in_line`: idzie w rzędzie, więc nie omija tych, którzy właśnie idą przed nim (staged).
func go_to(target: Vector2i, in_line := false) -> void:
	if _walls.is_empty():
		_walls = walls(get_tree().get_nodes_in_group("blockers"))
	var path := StrollPlan.find_path(cell, target, func(c: Vector2i) -> bool: return _can_walk(c) and (c == target or _is_free(c, in_line)))
	if path.is_empty():
		path = StrollPlan.find_path(cell, target, _can_walk)
	for next in path:
		await _step(next - cell)
	_walk.reset()
	face(facing)


## Wychodzi z mapy w stronę `direction` (drzwi) i na niej nie zostaje.
func leave(direction: Vector2i) -> void:
	create_tween().tween_property(self, "modulate:a", 0.0, step_time)
	await _step(direction)
	_remove()


## Kratki zajęte na stałe (`nodes`: obiekty i przejścia mapy); mieszkańcy się nie liczą, bo się ruszają.
static func walls(nodes: Array[Node]) -> Dictionary:
	var cells := {}
	for node in nodes:
		if node is MapObject and not node is Townsperson:
			for c: Vector2i in node.covered_cells():
				cells[c] = true
		elif node is MapExit:
			for y in node.area.size.y:
				for x in node.area.size.x:
					cells[Grid.to_cell(node.position) + node.area.position + Vector2i(x, y)] = true
	return cells


func _can_walk(c: Vector2i) -> bool:
	return not _walls.has(c) and _ground.get_cell_source_id(c) != -1 and _obstacles.get_cell_source_id(c) == -1


func _is_free(c: Vector2i, in_line := false) -> bool:
	var hero := get_tree().get_first_node_in_group("hero") as Hero
	if hero and hero.cell == c:
		return false
	return not get_tree().get_nodes_in_group("townspeople").any(func(t: Townsperson) -> bool: return t.cell == c and not (in_line and t.staged))


func _step(direction: Vector2i) -> void:
	_moving = true
	facing = direction
	cell += direction  # zajmuje kratkę od razu, żeby nikt inny na nią nie wszedł
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "position", Grid.to_position(cell), step_time)
	var shift := Doorway.shift_on_map(get_tree(), cell, direction.x == 0)
	for part: Node2D in [_sprite, get_node("Shadow") as Node2D]:
		tween.tween_property(part, "position:x", float(shift), step_time)
	tween.tween_method(func(progress: float) -> void:
		_sprite.texture = frames.get_frame_texture(Hero.WALK + Hero.DIRECTION_NAMES[facing], _walk.frame_at(progress)), 0.0, 1.0, step_time)
	await tween.finished
	_moving = false
	_walk.next_step()
	if _plan.has_arrived(cell):
		_walk.reset()
		_pause = randf_range(stay_min, stay_max)
		face(looks[_plan.stop] if _plan.stop < looks.size() else facing)


func _glance() -> void:
	_pause = randf_range(stay_min, stay_max)
	if not looks.is_empty():
		_look = (_look + 1) % looks.size()
		face(looks[_look])
