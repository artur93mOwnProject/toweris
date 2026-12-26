class_name SparkField
extends RefCounted
## Gdzie w walce z bossem płoną dwie iskry bohatera (bez sceny, do testów). W turze wolno przełożyć jedną,
## nie tracąc ruchu. Korzeń, który podciął bossa, przez kilka rund dymi i nie przyjmuje iskier.

enum Place { HERO, FOE, ROOT }

var arena: BossArena
var raging := false
var _places: Array[Place] = []
var _moved := false
var _rest := 0


## Boss nie padnie, zanim wpadnie w szał: jeden potężny cios nie pominie drugiej części walki.
func _init(boss: Battler) -> void:
	arena = boss.stats.arena
	boss.hp_floor = floori(boss.max_hp() * arena.rage_below)
	for i in RootLight.SPARKS:
		_places.append(Place.HERO)


func count(place: Place) -> int:
	return _places.count(place)


func root_rest() -> int:
	return _rest


func start_turn() -> void:
	_moved = false


func start_round() -> void:
	_rest = maxi(_rest - 1, 0)


func has_move() -> bool:
	return not _moved


func can_move_to(place: Place) -> bool:
	return has_move() and count(place) < _places.size() and not (place == Place.ROOT and _rest > 0)


## Przekłada jedną iskrę: najpierw tę przy bohaterze, a do bohatera wraca najpierw ta z bossa.
func move_to(place: Place) -> bool:
	if not can_move_to(place):
		return false
	for from: Place in [Place.HERO, Place.FOE, Place.ROOT]:
		if from != place and count(from) > 0:
			_places[_places.find(from)] = place
			break
	_moved = true
	return true


func hero_bonus() -> float:
	return count(Place.HERO) * arena.hero_bonus


## Iskry na bossie parzą go na końcu jego tury, także przez pancerz; zwraca zabrane HP.
func burn(hero: Battler, boss: Battler) -> int:
	if count(Place.FOE) == 0 or not boss.is_alive():
		return 0
	return boss.take_damage(FireRules.damage(hero, boss, arena.burn_share * count(Place.FOE)))


## Boss rusza z mocnym ciosem: korzeń z iskrą go podcina (przełamanie), iskry wracają, a korzeń dymi.
func trip(hero: Battler, boss: Battler) -> bool:
	if count(Place.ROOT) == 0:
		return false
	boss.break_stance(hero)
	_call_back(Place.ROOT)
	_rest = arena.root_rest
	return true


## Ranny boss od razu wpada w szał (raz): przerywa szykowany cios, strząsa iskry i ma nowy mocny cios.
## Przełamany zostaje przełamany, żeby następny cios bohatera nadal bolał.
func enrage(boss: Battler) -> bool:
	if raging or not boss.is_alive() or boss.hp > boss.max_hp() * arena.rage_below:
		return false
	raging = true
	boss.hp_floor = 0
	boss.charge.move = arena.rage_move
	boss.charge.charging = false
	_call_back(Place.FOE)
	return true


func _call_back(from: Place) -> void:
	for i in _places.size():
		if _places[i] == from:
			_places[i] = Place.HERO
