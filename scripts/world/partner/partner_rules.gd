class_name PartnerRules
extends RefCounted
## Zasady towarzysza na mapie (bez węzłów): idzie po śladach bohatera, zamienia się z nim miejscami, a na rozkaz staje
## na wskazanej płycie i czeka, aż bohater go zawoła. Rozkaz, którego nie da się wykonać, niczego nie zmienia.
## `can_walk`: (kratka) -> bool, jak zawsze przy szukaniu drogi; zapora trzymana tylko przez niego liczy się jako zamknięta.

enum Order { FOLLOW, STAY }
enum Hint { NONE, STAY, CALL }  ## co teraz zrobi klawisz akcji przy płytach

const FAR := 10  ## dalej (kroki) towarzysz nie biegnie, tylko staje od razu przy bohaterze
const NEAR := 3  ## tak blisko (kratki) towarzysz jest „razem z bohaterem”, choć jeszcze dobiega

var cell := Vector2i.ZERO
var order := Order.FOLLOW
var post := Vector2i.ZERO  ## gdzie czeka (tylko STAY)

var _trail: Array[Vector2i] = []  # kratki, z których bohater zszedł, od najstarszej


## Staje obok bohatera i idzie za nim (wejście na mapę, bohater przeniesiony).
func join(spot: Vector2i) -> void:
	cell = spot
	order = Order.FOLLOW
	_trail.clear()


## Od razu czeka na swojej kratce (wczytany zapis).
func wait_at(spot: Vector2i) -> void:
	cell = spot
	_stay(spot)


## Bohater zszedł z `from` na `to`. Kto wchodzi na towarzysza, zamienia się z nim miejscami i zdejmuje go z posterunku.
func hero_moved(from: Vector2i, to: Vector2i) -> void:
	if cell == to:
		order = Order.FOLLOW
		_trail = [from]
	elif order == Order.FOLLOW:
		_trail.append(from)


## „Stań tu”; false = nie ma tam drogi.
func send_to(spot: Vector2i, can_walk: Callable) -> bool:
	if cell != spot and StrollPlan.find_path(cell, spot, can_walk).is_empty():
		return false
	_stay(spot)
	return true


## „Chodź”; false = nie dojdzie, więc zostaje na posterunku.
func recall(hero_cell: Vector2i, can_walk: Callable) -> bool:
	if order == Order.FOLLOW:
		return true
	var path := _path_to_hero(hero_cell, can_walk)
	if path.is_empty() and not is_beside(hero_cell):
		return false
	order = Order.FOLLOW
	_trail = path
	return true


## Podpowiedź przy płytach: przed płytą klawisz akcji wysyła na nią towarzysza albo go stamtąd woła,
## a stojąc na płycie, w pustą stronę, woła go z jego posterunku. `plates`: kratki płyt.
func hint(hero_cell: Vector2i, ahead: Vector2i, plates: Array) -> Hint:
	if plates.has(ahead):
		return Hint.CALL if order == Order.STAY and post == ahead else Hint.STAY
	if plates.has(hero_cell) and order == Order.STAY and post != hero_cell:
		return Hint.CALL
	return Hint.NONE


## Bohater znalazł się dalej niż o krok (scenka): towarzysz dochodzi, jeśli to blisko.
func catch_up(hero_cell: Vector2i, can_walk: Callable) -> bool:
	_trail = _path_to_hero(hero_cell, can_walk)
	return is_beside(hero_cell) or (not _trail.is_empty() and _trail.size() <= FAR)


## Kierunek następnego kroku; ZERO = stoi (jest na miejscu albo czeka, aż otworzy się droga).
func next_step(hero_cell: Vector2i, can_walk: Callable) -> Vector2i:
	if order == Order.STAY:
		var way := StrollPlan.find_path(cell, post, can_walk)
		return way[0] - cell if not way.is_empty() else Vector2i.ZERO
	_drop_loops()
	if _trail.is_empty() and is_beside(hero_cell):
		return Vector2i.ZERO
	if _trail.is_empty() or not _are_neighbours(cell, _trail[0]) or not can_walk.call(_trail[0]):
		_trail = _path_to_hero(hero_cell, can_walk)
	return _trail[0] - cell if not _trail.is_empty() else Vector2i.ZERO


## Towarzysz wszedł na `spot`.
func arrive(spot: Vector2i) -> void:
	cell = spot
	if not _trail.is_empty() and _trail[0] == spot:
		_trail.pop_front()


func is_at_post() -> bool:
	return order == Order.STAY and cell == post


func is_beside(hero_cell: Vector2i) -> bool:
	return cell == hero_cell or _are_neighbours(cell, hero_cell)


## Idzie za bohaterem i jest tuż obok (warunek wyjścia z mapy i zadań we dwóch).
func is_with(hero_cell: Vector2i) -> bool:
	var gap := (hero_cell - cell).abs()
	return order == Order.FOLLOW and gap.x + gap.y <= NEAR


## Ile kratek ma jeszcze do przejścia śladem (gdy dużo, przyspiesza).
func distance_left() -> int:
	return _trail.size()


func _stay(spot: Vector2i) -> void:
	order = Order.STAY
	post = spot
	_trail.clear()


## Droga na kratkę tuż przed bohaterem.
func _path_to_hero(hero_cell: Vector2i, can_walk: Callable) -> Array[Vector2i]:
	var path := StrollPlan.find_path(cell, hero_cell, func(c: Vector2i) -> bool: return c == hero_cell or can_walk.call(c))
	path.pop_back()
	return path


## Bohater się kręcił: ślad, który wraca tam, gdzie towarzysz już stoi, można skrócić.
func _drop_loops() -> void:
	var last := _trail.rfind(cell)
	if last >= 0:
		_trail = _trail.slice(last + 1)


static func _are_neighbours(a: Vector2i, b: Vector2i) -> bool:
	var gap := (a - b).abs()
	return gap.x + gap.y == 1
