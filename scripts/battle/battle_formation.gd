class_name BattleFormation
extends RefCounted
## Jeden sposób ustawienia walki w kratkach (bez mapy): poziomo (drużyna po lewej, potwory po prawej) albo
## pionowo (drużyna na dole, potwory na górze). BattleArena wybiera ten, który mieści się na mapie.

## Szyk strony: x wzdłuż linii walki w głąb własnej strony, y w poprzek. Kolejni stoją 3 kratki w głąb,
## żeby ich znaczniki (ikony, nazwa, pasek) nie wchodziły na sylwetki stojących z przodu.
const ROW: Array[Vector2i] = [Vector2i(0, 0), Vector2i(3, -2), Vector2i(3, 2), Vector2i(6, 0)]
const TIGHT_ROW: Array[Vector2i] = [Vector2i(0, 0), Vector2i(2, -2), Vector2i(2, 2), Vector2i(4, 0)]
## W pionie strony stoją szeroko, a nie głęboko: głębia zabrałaby miejsce kwiatowi i komunikatom.
const COLUMN: Array[Vector2i] = [Vector2i(0, 0), Vector2i(0, 3), Vector2i(0, -3), Vector2i(0, 6)]
const TIGHT_COLUMN: Array[Vector2i] = [Vector2i(0, 0), Vector2i(0, 2), Vector2i(0, -2), Vector2i(1, 4)]
const ROW_AIM := Vector2(0, -4)  ## środek walki względem środka ekranu (dół zajmuje kwiat i karta drużyny)
const COLUMN_AIM := Vector2(90, 14)  ## w pionie obok kwiatu, żeby nie zasłaniał drużyny

var gap: int  ## kratki między pierwszymi walczącymi
var vertical: bool
var cost: float  ## o tyle kratek dalej wolno szukać miejsca na lepsze ustawienie, zanim wygra to
var _offsets: Array[Vector2i]


func _init(front_gap: int, is_vertical: bool, offsets: Array[Vector2i], extra_cost: float) -> void:
	gap = front_gap
	vertical = is_vertical
	_offsets = offsets
	cost = extra_cost


## Ustawienia od najlepszego: szeroko w poziomie, ciaśniej, w pionie.
static func all() -> Array[BattleFormation]:
	return [
		BattleFormation.new(10, false, ROW, 0.0),
		BattleFormation.new(8, false, ROW, 2.0),
		BattleFormation.new(6, true, COLUMN, 3.0),
		BattleFormation.new(7, false, TIGHT_ROW, 4.0),
		BattleFormation.new(5, true, COLUMN, 4.0),
		BattleFormation.new(6, true, TIGHT_COLUMN, 5.0),
		BattleFormation.new(5, true, TIGHT_COLUMN, 6.0),
		BattleFormation.new(5, false, TIGHT_ROW, 7.0),
		BattleFormation.new(4, true, TIGHT_COLUMN, 8.0),
	]


func aim() -> Vector2:
	return COLUMN_AIM if vertical else ROW_AIM


## Kratka pierwszego bohatera, gdy środek walki wypada w punkcie `middle` (piksele).
func front_cell(middle: Vector2) -> Vector2i:
	var back := Vector2.DOWN if vertical else Vector2.LEFT
	return Grid.to_cell(middle + back * gap * Grid.TILE_SIZE / 2.0)


func hero_cell(front: Vector2i, index: int) -> Vector2i:
	var offset := _offsets[index]
	return front + (Vector2i(offset.y, offset.x) if vertical else Vector2i(-offset.x, offset.y))


func monster_cell(front: Vector2i, index: int) -> Vector2i:
	var offset := _offsets[index]
	return front + (Vector2i(offset.y, -gap - offset.x) if vertical else Vector2i(gap + offset.x, offset.y))
