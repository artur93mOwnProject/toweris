class_name Partner
extends Townsperson
## Towarzysz widoczny na mapie: idzie krok za bohaterem i słucha rozkazów (PartnerRules; tu tylko ruch, dymki i zapis).
## Działa tylko na mapach z tym węzłem (labirynt, drzwi Hanataki). Nikomu nie stoi na drodze.
## „Stań tu” daje płyta (RootPlate), „chodź” ta sama płyta albo Enter w puste miejsce: bohater woła.
## W scence: Partner.for_map(mapa), set_staged(true), go_to, face; po set_staged(false) sam wraca za bohatera.
## W walce znika z mapy, bo walczy jego postać z BattleStage.

const GROUP := "partners"
const HURRY := 0.8  ## tyle razy krótszy krok, gdy został z tyłu
const RETRY := 0.3  ## co tyle sekund sprawdza, czy droga się otworzyła
const DEAF_AFTER_BATTLE := 600  ## tyle ms po walce Enter jeszcze nie woła (kończył walkę)
const BUBBLE_TIME := 1.1
const HEAD := Vector2(0, -36)  ## czubek ogonka dymka nad stopami
const BATTLE_NEAR := 48.0  ## z tak bliska (piksele) wbiega do walki ze swojego miejsca
const STAY_ICON := preload("res://assets/ui/marker/partner_stay.png")
const COME_ICON := preload("res://assets/ui/marker/partner_come.png")
const BLOCKED_ICON := preload("res://assets/ui/marker/partner_blocked.png")

var rules := PartnerRules.new()

var _hero: Hero
var _hero_seen := Vector2i.ZERO  # ostatnio widziana kratka bohatera
var _wait_left := 0.0
var _deaf_until := 0
var _usual_step := 0.0
var _paths: PartnerGround


func _ready() -> void:
	super()
	if is_queued_for_deletion():
		return
	add_to_group(GROUP)
	remove_from_group("interactables")  # rozkazy daje płyta, nie rozmowa
	remove_from_group("blockers")
	_usual_step = step_time
	var saved := Game.spawn_cell if Game.spawn_from_save else Game.NO_SPAWN  # mapa zaraz to wyczyści
	var map := get_parent() as FloorMap
	if map:
		map.battle_started.connect(func(_monster: Monster) -> void: hide())
		map.battle_finished.connect(func(_monster: Monster, _result: Battle.Result) -> void: _return_from_battle())
	set_process(false)
	if not get_parent().is_node_ready():
		await get_parent().ready  # bohater staje na swojej kratce dopiero w _ready mapy
	_hero = get_tree().get_first_node_in_group("hero") as Hero
	if _hero == null:
		return
	_hero_seen = _hero.cell
	_hero.step_started.connect(func(_c: Vector2i) -> void: _advance())
	_hero.interacted.connect(_on_hero_interacted)
	_take_place(saved)
	set_process(true)
	get_parent().add_child(PlateHint.new(self, _hero), true)


## Towarzysz na mapie `map`; null, gdy go tam nie ma.
static func for_map(map: Node) -> Partner:
	for partner: Partner in map.get_tree().get_nodes_in_group(GROUP):
		if partner.get_parent() == map and not partner.is_queued_for_deletion():
			return partner
	return null


## Skąd wbiega do walki: z miejsca na mapie, a gdy został daleko, zza bohatera.
static func battle_spot(tree: SceneTree, hero_spot: Vector2) -> Vector2:
	var partner := tree.get_first_node_in_group(GROUP) as Node2D
	return partner.global_position if partner and partner.global_position.distance_to(hero_spot) <= BATTLE_NEAR else hero_spot


func blocks(_c: Vector2i) -> bool:
	return false


func is_moving() -> bool:
	return _moving


func is_with_hero() -> bool:
	return _hero != null and rules.is_with(_hero.cell)  # przed ustawieniem mapy jeszcze go nie ma


## Enter na płycie: czekający na niej wraca do bohatera, każdy inny idzie na nią stanąć.
func order_at(plate: RootPlate) -> void:
	if rules.order == PartnerRules.Order.STAY and rules.post == plate.cell:
		call_back()
	else:
		_answer(rules.send_to(plate.cell, _can_walk), STAY_ICON)


func call_back() -> void:
	_answer(rules.recall(_hero.cell, _can_walk), COME_ICON)


## Dymek ze znakiem nad głową na chwilę.
func show_sign(icon: Texture2D, frame := IconBubble.Frame.CALM) -> void:
	add_sign(self, icon, frame)


static func add_sign(target: Node2D, icon: Texture2D, frame := IconBubble.Frame.CALM) -> void:
	var old := target.get_node_or_null("OrderSign")
	if old:
		old.free()
	var bubble := IconBubble.new()
	bubble.name = "OrderSign"
	bubble.position = HEAD
	bubble.z_index = QuestMarkerView.LAYER_ABOVE_MAP
	bubble.show_icon(frame, icon)
	target.add_child(bubble)
	bubble.create_tween().tween_callback(bubble.queue_free).set_delay(BUBBLE_TIME)


## Scenka oddaje towarzysza: stamtąd, gdzie go zostawiła, znowu idzie za bohaterem.
func set_staged(on: bool) -> void:
	super(on)
	step_time = _usual_step
	if not on and _hero:
		_hero_seen = _hero.cell
		rules.join(cell)
		_remember_post()


func place_at(c: Vector2i) -> void:
	super(c)
	rules.cell = c


func _process(delta: float) -> void:
	if staged or Game.changing_map:
		return
	_wait_left -= delta
	if _hero.cell != _hero_seen or _wait_left <= 0.0:
		_wait_left = RETRY
		_advance()


## Zapis gry: czeka na swojej płycie. Zwykłe wejście na mapę (albo bohater cofnięty na jej początek): idzie razem z nim.
func _take_place(saved: Vector2i) -> void:
	var kept := saved != Game.NO_SPAWN and (_hero.cell - saved).length() <= ResumeSpot.REACH
	for plate: RootPlate in get_tree().get_nodes_in_group(RootPlate.GROUP):
		if kept and Game.has_flag(plate.wait_flag):
			super.place_at(plate.cell)
			rules.wait_at(plate.cell)
			face(Vector2i.DOWN)
			return
	_rejoin()


## Obok bohatera: za jego plecami, a gdy tam ciasno, z boku.
func _rejoin() -> void:
	_hero_seen = _hero.cell
	var spot := _hero.cell
	for side: Vector2i in [-_hero.facing, Vector2i(_hero.facing.y, _hero.facing.x), -Vector2i(_hero.facing.y, _hero.facing.x), _hero.facing]:
		if _can_walk(_hero.cell + side) and not _is_exit(_hero.cell + side):
			spot = _hero.cell + side
			break
	super.place_at(spot)
	rules.join(spot)
	face(_hero.facing)
	_remember_post()


func _advance() -> void:
	_watch_hero()
	if _moving or staged or not visible:
		return
	var direction := rules.next_step(_hero.cell, _can_walk)
	if direction == Vector2i.ZERO:
		_walk.reset()
		face(facing)
		return
	step_time = _hero.step_length() * (HURRY if rules.distance_left() > 1 else 1.0)
	rules.arrive(cell + direction)
	await _step(direction)
	if not staged:
		_advance()  # bez przerwy na klatkę, jak bohater


func _watch_hero() -> void:
	if _hero.cell == _hero_seen or staged:
		return
	var gap := (_hero.cell - _hero_seen).abs()
	if gap.x + gap.y > 1:
		if _moving:
			return
		_hero_seen = _hero.cell
		if rules.order == PartnerRules.Order.STAY or not rules.catch_up(_hero.cell, _can_walk):
			_rejoin()  # bohater przeniesiony daleko, a nie doszedł
		return
	rules.hero_moved(_hero_seen, _hero.cell)
	_hero_seen = _hero.cell
	_remember_post()


func _return_from_battle() -> void:
	show()
	_deaf_until = Time.get_ticks_msec() + DEAF_AFTER_BATTLE


## Klawisz akcji w puste miejsce to zawołanie.
func _on_hero_interacted(target: Vector2i) -> void:
	if rules.order == PartnerRules.Order.FOLLOW or staged or Time.get_ticks_msec() < _deaf_until or DialogueService.is_playing or Game.changing_map:
		return
	for thing: Interactable in get_tree().get_nodes_in_group("interactables"):
		if thing.addressed_at(target):
			return
	call_back()


func _answer(agreed: bool, icon: Texture2D) -> void:
	Sound.play(&"confirm" if agreed else &"cancel")
	if agreed:
		show_sign(icon)
		_remember_post()
		_advance()
		return
	show_sign(BLOCKED_ICON, IconBubble.Frame.DANGER)
	if not get_viewport_rect().has_point(get_global_transform_with_canvas().origin):
		add_sign(_hero, BLOCKED_ICON, IconBubble.Frame.DANGER)  # Asebiego nie widać, więc odpowiedź jest przy bohaterze


## Posterunek zapisuje się jako flaga płyty, więc zapis gry niczego więcej nie potrzebuje.
func _remember_post() -> void:
	for plate: RootPlate in get_tree().get_nodes_in_group(RootPlate.GROUP):
		var waits := rules.order == PartnerRules.Order.STAY and rules.post == plate.cell
		if waits and not Game.has_flag(plate.wait_flag):
			Game.set_flag(plate.wait_flag)
		elif not waits and Game.has_flag(plate.wait_flag):
			Game.clear_flag(plate.wait_flag)


## Droga dla towarzysza: jak dla bohatera, ale zapora, którą sam trzyma otwartą, zamknie się, gdy zejdzie z płyty.
func _can_walk(c: Vector2i) -> bool:
	if _paths == null:
		_paths = PartnerGround.new(get_tree(), _ground, _obstacles)
	return _paths.is_free(c, self)


func _is_exit(c: Vector2i) -> bool:
	return get_tree().get_nodes_in_group("map_exits").any(func(exit: MapExit) -> bool: return exit.contains(c))


## Na mapie nie ma własnego rytmu dnia: kroki prowadzi _advance.
func _step(direction: Vector2i) -> void:
	await super(direction)
	_pause = 0.0
