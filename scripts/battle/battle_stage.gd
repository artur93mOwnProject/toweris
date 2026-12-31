class_name BattleStage
extends Node
## Scena walki na mapie (bez reguł): postacie z mapy, ich miejsca sprzed walki, przyciemnione tło, warstwa
## efektów i kamera. Na początku mapa przygasa, inne potwory i drzewa z pola walki znikają, walczący wybiegają
## na arenę (BattleArena); po walce wszystko wraca na swoje miejsce. W trakcie walki biegi i doskoki postaci.
## Proste obliczenia ruchu są statyczne (testy w tests/battle/test_battle_stage.gd).
## Użycie: place() przy ustawianiu walki, cast() gdy znane są drużyny, potem enter() ... leave().

const MESSAGE_BOTTOM := 54.0  ## dotąd od góry ekranu sięga okienko komunikatu
const RUN_SPEED := 220.0  ## bieg na arenę i z powrotem (piksele na sekundę)
const CRAWL_TIME := 1.0
const GUEST_SPEED := 620.0
const HOP_HEIGHT := 6.0  ## potwór skacze w biegu
const HOP_TIME := 0.2
const ACTOR_Z := 90  ## walczący nad przyciemnieniem mapy
const BACKDROP_Z := 80
const GUEST_ENTRY := 260.0  ## z tak daleka (piksele za drużyną) wbiega sojusznik, który dołącza w trakcie walki
const ROOTS_OFFSET := Vector2(0, -14)  ## korzenie sięgają bohaterowi do piersi
const FX_Z := 100  ## efekty, liczby i znaczniki nad wszystkim
const GUARD_TINT := Color(0.72, 0.85, 1.0)  ## potwór w całym pancerzu jest chłodniejszy, „lśniący”
const GUARD_SHEEN := preload("res://data/materials/guard_sheen.tres")  ## i przebiega po nim połysk

var camera: CameraDirector  ## w walce kamera stoi nad areną zamiast iść za bohaterem
var fx_root: Node2D  ## warstwa efektów na mapie, nad walczącymi

var guest_slots := 0  ## tyle miejsc za drużyną czeka na sojuszników (join); ustaw przed enter()

var raging := false  ## boss w drugiej części walki stoi inaczej (MonsterPose)

var _world: Node2D
var _guests: Array[Battler] = []
var _companions: Array[Battler] = []  # członkowie drużyny, których na mapie nie widać (BattlerStats.fighter)
var _heroes: Array[Hero] = []
var _monsters: Array[Monster] = []
var _can_stand := Callable()  # (cell: Vector2i) -> bool: czy na kratce można stanąć (arena omija drzewa)
var _party: Array[Battler] = []
var _enemies: Array[Battler] = []
var _actors := {}  # Battler -> BattleActor
var _homes := {}  # Battler -> pozycja na mapie przed walką (globalna)
var _home_z := {}  # Battler -> z_index węzła przed walką
var _hidden: Array[Node2D] = []  # inne potwory schowane na czas walki
var _cover := ArenaCover.new()  # drzewa i obiekty z pola walki znikają na czas walki
var _backdrop: BattleBackdrop
var _arena: BattleArena


## Gdzie toczy się walka: `world` to korzeń mapy, `heroes` i `monsters` to postacie na mapie;
## `can_stand`: (cell: Vector2i) -> bool, gdzie wolno stanąć. Na mapie pojawiają się (jeszcze niewidoczne)
## tło walki i warstwa efektów.
func place(world: Node2D, heroes: Array[Hero], monsters: Array[Monster], can_stand: Callable) -> void:
	_world = world
	_heroes = heroes
	_monsters = monsters
	_can_stand = can_stand
	for hero in _heroes:
		hero.set_battle_look(true)
	camera = CameraDirector.new(get_viewport().get_camera_2d())
	_backdrop = BattleBackdrop.new()
	_backdrop.name = "BattleBackdrop"  # węzły na mapie zawsze z nazwą (zob. tests/maps/test_scene_names.gd)
	_backdrop.z_index = BACKDROP_Z
	_backdrop.modulate.a = 0.0
	_backdrop.process_mode = Node.PROCESS_MODE_ALWAYS  # mapa stoi w pauzie, tło walki nie
	world.add_child(_backdrop)
	fx_root = Node2D.new()
	fx_root.name = "BattleFx"
	fx_root.z_index = FX_Z
	fx_root.process_mode = Node.PROCESS_MODE_ALWAYS
	world.add_child(fx_root)


## Kto walczy: `party` i `enemies` w kolejności postaci z place(). Zapamiętuje ich miejsca na mapie. Członek
## drużyny bez postaci na mapie pojawia się obok pierwszego bohatera tylko na czas walki.
func cast(party: Array[Battler], enemies: Array[Battler]) -> void:
	assert(party.size() >= _heroes.size() and enemies.size() == _monsters.size(),
		"Tylu walczących, ile postaci na mapie z place()")
	_party = party
	_enemies = enemies
	for i in party.size():
		_add_actor(party[i], _heroes[i] if i < _heroes.size() else _summon(party[i]))
		arm(party[i])
	for i in enemies.size():
		_add_actor(enemies[i], _monsters[i])


## Postać na mapie walczącego (punkty do efektów, grafika).
func actor(battler: Battler) -> BattleActor:
	return _actors[battler]


## Miniatury głów wszystkich walczących (Battler -> Texture2D) do kolejki tur.
func heads() -> Dictionary:
	var result := {}
	for b: Battler in _actors:
		result[b] = b.stats.turn_icon if b.stats.turn_icon else (_actors[b] as BattleActor).head()
	return result


## Mapa przygasa, inne potwory i obiekty z pola walki znikają, walczący wybiegają na arenę, kamera staje
## na jej środku.
func enter() -> void:
	var view := get_viewport().get_visible_rect().size
	_arena = BattleArena.layout(actor(_party[0]).feet(), actor(_enemies[0]).feet(), camera.map_rect(), view,
			_can_stand, _party.size() + guest_slots, _enemies.size())
	_backdrop.show_at(_arena.center, view, (_arena.hero_spots[0] + _arena.monster_spots[0]) / 2.0, _arena.vertical)
	_hide_bystanders()
	_clear_field()
	camera.hold()
	camera.move_to(_arena.center - Vector2(0, headroom(_tallest(), _arena, view)))
	var runs: Array[Array] = []  # [BattleActor, punkt]
	for i in _party.size():
		runs.append([actor(_party[i]), _arena.hero_spots[i]])
	for i in _enemies.size():
		runs.append([actor(_enemies[i]), _arena.monster_spots[i]])
	await _run_all(runs)
	for b: Battler in _actors:
		face_opponents(b)


## O ile wyżej ma patrzeć kamera, żeby głowa potwora wysokiego na `height` pikseli nie chowała się pod komunikatami.
## Stopy nikogo nie schodzą przy tym na kwiat walki.
static func headroom(height: float, arena: BattleArena, view: Vector2) -> float:
	var on_screen := func(spot: Vector2) -> float: return spot.y - arena.center.y + view.y / 2.0
	var top := INF
	var lowest := 0.0
	for spot in arena.monster_spots:
		top = minf(top, on_screen.call(spot) - height)
	for spot in arena.monster_spots + arena.hero_spots:
		lowest = maxf(lowest, on_screen.call(spot))
	return roundf(clampf(MESSAGE_BOTTOM - top, 0.0, maxf(BattleArena.SCREEN_BOTTOM - lowest, 0.0)))


func _tallest() -> float:
	var height := 0.0
	for enemy in _enemies:
		height = maxf(height, actor(enemy).feet().y - actor(enemy).top().y)
	return height


## Do drużyny dołącza `guest` (postać `node`, jeszcze nie na mapie): wbiega zza niej na swoje miejsce.
func join(guest: Battler, node: GuestFighter) -> void:
	assert(_guests.size() < guest_slots, "Najpierw guest_slots")
	var spot := _arena.hero_spots[_party.size() + _guests.size()]
	node.process_mode = Node.PROCESS_MODE_ALWAYS  # mapa stoi w pauzie
	_world.add_child(node, true)
	node.global_position = spot - Vector2(_arena.hero_facing()) * GUEST_ENTRY
	_guests.append(guest)
	_add_actor(guest, node)
	await run_to(guest, spot, GUEST_SPEED)
	face_opponents(guest)


## Korzenie `roots` (RootGrip) wyrastają na bohaterze `held`: osobny cel, rysowany przed nim.
func bind_with(roots: Battler, held: Battler) -> void:
	var node := Node2D.new()
	node.name = "Roots"
	node.process_mode = Node.PROCESS_MODE_ALWAYS  # mapa stoi w pauzie
	var sprite := AnimatedSprite2D.new()
	sprite.name = "Sprite"
	sprite.sprite_frames = roots.stats.battle_frames
	sprite.offset = ROOTS_OFFSET
	node.add_child(sprite)
	_world.add_child(node, true)
	node.global_position = actor(held).feet() + Vector2.DOWN  # przed bohaterem także przy sortowaniu po y
	_add_actor(roots, node)
	sprite.play(MonsterLook.IDLE)


## Korzenie puściły: znikają z mapy.
func unbind(roots: Battler) -> void:
	actor(roots).node.queue_free()
	for state: Dictionary in [_actors, _homes, _home_z]:
		state.erase(roots)


## Po walce: wszyscy (bez pokonanych potworów) wracają na swoje kratki, kamera do bohatera, mapa się
## rozjaśnia, obiekty wracają, tło i efekty znikają z mapy.
func leave() -> void:
	_backdrop.hide_away()
	camera.move_to(_homes[_party[0]])
	var uncover := create_tween().set_parallel()
	uncover.tween_interval(BattleBackdrop.FADE_TIME)
	_cover.uncover(uncover)
	for enemy in _enemies:
		if not enemy.is_alive() and actor(enemy).node.visible:  # leży (BossRage.stays_down): wlecze się na swoje miejsce
			uncover.tween_property(actor(enemy).node, "global_position", _homes[enemy], CRAWL_TIME)
	var runs: Array[Array] = []
	for b: Battler in _actors:
		if b.is_alive() and returns_home(b, _party):  # pokonany leży do końca, nie biegnie
			runs.append([actor(b), _homes[b]])
	await _run_all(runs)
	if uncover.is_running():
		await uncover.finished
	for b: Battler in _actors:
		var a := actor(b)
		a.node.global_position = _homes[b]
		a.node.z_index = _home_z[b]
		a.visual.process_mode = Node.PROCESS_MODE_INHERIT
		if returns_home(b, _party):
			a.visual.modulate = Color.WHITE
			a.visual.material = null
	for hero in _heroes:
		hero.set_battle_look(false)
	for guest in _guests + _companions:
		actor(guest).node.queue_free()
	_heroes[0].face(facing_after(_homes[_party[0]], _homes[_enemies[0]]))
	camera.release()
	for node in _hidden:
		node.show()
	_cover.put_back()
	_backdrop.queue_free()
	fx_root.queue_free()


## Bieg postaci do punktu `to` (globalnie): bohater biegnie z animacją chodu, potwór podskakuje.
func run_to(battler: Battler, to: Vector2, speed: float) -> void:
	await _run(actor(battler), to, speed)


## Bohater bierze do ręki broń, którą ma założoną (na początku walki i po zmianie ekwipunku).
func arm(battler: Battler) -> void:
	var weapon := battler.equipment.weapon
	(actor(battler).node as Fighter).hold(weapon.battle_frames if weapon else null)


## Zamach przed ciosem (`motion`: cios albo rzucanie ognia); wraca, gdy cios dosięga celu.
func swing(battler: Battler, motion := Motion.ATTACK) -> void:
	var time := play(battler, motion) * Motion.REACH
	if time > 0.0:
		await get_tree().create_timer(time).timeout


## Zaczyna ruch walki postaci i zwraca jego czas (0 = postać go nie ma).
func play(battler: Battler, motion: StringName) -> float:
	var a := actor(battler)
	if a.node is Fighter:
		return (a.node as Fighter).play_motion(motion)
	return MonsterLook.play_motion(a.visual as AnimatedSprite2D, motion) if a.visual is AnimatedSprite2D else 0.0


## W którą stronę postać ma wrogów (jednostkowy wektor na mapie).
func forward(battler: Battler) -> Vector2:
	var side := Vector2(_arena.hero_facing())
	return -side if _enemies.has(battler) else side


## Trafiona postać krzywi się z bólu; zasłonięty obroną bohater zostaje w swojej pozie.
func flinch(battler: Battler) -> void:
	if not battler.defending:
		play(battler, Motion.HURT)


## Pokonana postać upada; wraca, gdy leży.
func fall(battler: Battler) -> void:
	var time := play(battler, Motion.DEFEAT)
	if time > 0.0:
		await get_tree().create_timer(time).timeout


## Koniec pozy obrony.
func relax(battler: Battler) -> void:
	var a := actor(battler)
	if a.node is Fighter:
		(a.node as Fighter).relax()


## Postać patrzy na drugą stronę areny: w poziomie na boki, w pionie bohater w górę (potwory są rysowane przodem).
func face_opponents(battler: Battler) -> void:
	var a := actor(battler)
	if a.node is Fighter:
		(a.node as Fighter).face(_arena.hero_facing())
	elif a.visual is AnimatedSprite2D:
		(a.visual as AnimatedSprite2D).flip_h = _arena.hero_facing() != Vector2i.LEFT  # potwory domyślnie patrzą w prawo


## Żywe potwory wyglądają zgodnie ze swoim stanem: cały pancerz = chłodny odcień i połysk, do tego poza (MonsterPose).
func show_guards() -> void:
	for e in _enemies:
		if e.is_alive():
			var visual := actor(e).visual
			visual.modulate = guard_tint(e)
			visual.material = GUARD_SHEEN if e.has_guard_up() else null
			if visual is AnimatedSprite2D:
				var sprite := visual as AnimatedSprite2D
				MonsterLook.stand(sprite, MonsterPose.of(e, raging, sprite.sprite_frames))


# --- Obliczenia (bez węzłów) ---

## Kolor postaci na polu walki: potwór w całym pancerzu ma chłodny odcień, reszta swój.
static func guard_tint(battler: Battler) -> Color:
	return GUARD_TINT if battler.has_guard_up() else Color.WHITE


## Czy walczący wraca na swoją kratkę: bohaterowie zawsze (też nieprzytomni), potwory tylko żywe.
static func returns_home(battler: Battler, party: Array[Battler]) -> bool:
	return battler.is_alive() or party.has(battler)


## W którą stronę patrzy bohater po walce: tam, gdzie stał potwór.
static func facing_after(hero_home: Vector2, enemy_home: Vector2) -> Vector2i:
	return Vector2i.RIGHT if enemy_home.x >= hero_home.x else Vector2i.LEFT


## Ile podskoków robi potwór w biegu trwającym `time` sekund (co najmniej jeden).
static func hops_for(time: float) -> int:
	return maxi(1, roundi(time / HOP_TIME))


## Który bieg trwa najdłużej (indeks w `distances`); na niego czekamy, reszta biegnie równolegle.
static func longest(distances: Array[float]) -> int:
	var best := 0
	for i in distances.size():
		if distances[i] > distances[best]:
			best = i
	return best


# --- Na mapie ---

## Postać członka drużyny w miejscu pierwszego bohatera; po walce tam wraca i znika.
func _summon(member: Battler) -> Fighter:
	assert(member.stats.fighter != null, "Członek drużyny potrzebuje postaci na czas walki (BattlerStats.fighter)")
	var node: Fighter = member.stats.fighter.instantiate()
	node.process_mode = Node.PROCESS_MODE_ALWAYS  # mapa stoi w pauzie
	_world.add_child(node, true)
	node.global_position = Partner.battle_spot(get_tree(), _heroes[0].global_position)
	_companions.append(member)
	return node


func _add_actor(battler: Battler, map_node: Node2D) -> void:
	var a := BattleActor.new(map_node)
	a.visual.process_mode = Node.PROCESS_MODE_ALWAYS  # animacja spoczynku gra mimo pauzy świata
	_home_z[battler] = a.node.z_index
	a.node.z_index = ACTOR_Z
	_actors[battler] = a
	_homes[battler] = a.feet()


## Wszyscy biegną naraz (`runs`: pary [BattleActor, punkt]); czeka, aż dobiegnie ostatni.
func _run_all(runs: Array[Array]) -> void:
	if runs.is_empty():
		return
	var distances: Array[float] = []
	for run in runs:
		distances.append((run[0] as BattleActor).feet().distance_to(run[1]))
	var slowest := longest(distances)
	for i in runs.size():
		if i != slowest:
			_run(runs[i][0], runs[i][1], RUN_SPEED)
	await _run(runs[slowest][0], runs[slowest][1], RUN_SPEED)


func _run(a: BattleActor, to: Vector2, speed: float) -> void:
	var distance := a.feet().distance_to(to)
	if distance < 1.0:
		return
	if a.node is Fighter:
		await (a.node as Fighter).run_to(to, speed)
		return
	var time := distance / speed
	var hops := hops_for(time)
	var base_y: float = a.visual.offset.y
	var arc := create_tween()
	for i in hops:
		arc.tween_property(a.visual, "offset:y", base_y - HOP_HEIGHT, time / hops / 2.0)
		arc.tween_property(a.visual, "offset:y", base_y, time / hops / 2.0)
	var move := create_tween()
	move.tween_property(a.node, "global_position", to.round(), time)
	await move.finished


## Inne potwory na mapie znikają na czas walki.
func _hide_bystanders() -> void:
	for node: Node2D in get_tree().get_nodes_in_group("monsters"):
		if not _monsters.has(node) and node.visible:
			node.hide()
			_hidden.append(node)


## Drzewa, kamienie i kłody (obiekty i kafelki warstwy przeszkód), które nachodzą na pole walki, znikają.
func _clear_field() -> void:
	var layers: Array[TileMapLayer] = []
	if _heroes[0].obstacles:
		layers.append(_heroes[0].obstacles)
	var tween := create_tween().set_parallel()
	tween.tween_interval(BattleBackdrop.FADE_TIME)
	_cover.cover(get_tree(), layers, _arena.field(), tween)
