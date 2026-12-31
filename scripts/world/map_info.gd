class_name MapInfo
extends RefCounted
## Spis jednej mapy potrzebny mapie w rogu: przejścia i obiekty, z którymi się rozmawia.
## Czytany ze sceny bez wstawiania jej do gry, więc cel można znaleźć także na innej mapie.


class Exit:
	var cells := Rect2i()  ## kratki przejścia na mapie
	var target := ""
	var open_flag := ""
	var has_locked_dialogue := false

	func _init(exit_cells: Rect2i, target_map: String, flag := "", locked_dialogue := false) -> void:
		cells = exit_cells
		target = target_map
		open_flag = flag
		has_locked_dialogue = locked_dialogue

	func is_open(has_flag: Callable) -> bool:
		return not MapExit.is_closed(target, open_flag, has_locked_dialogue, has_flag)


class Spot:
	var cell := Vector2i.ZERO
	var talk: Talk
	var done_flag := ""
	var presence := FlagGate.new("", "")  ## kiedy postać albo rzecz jest na mapie
	var moves_with := ""  ## od tej flagi stoi na `moves_to`
	var moves_to := Vector2i.ZERO

	func _init(spot_cell: Vector2i, spot_talk: Talk, flag := "") -> void:
		cell = spot_cell
		talk = spot_talk
		done_flag = flag

	func place(has_flag: Callable) -> Vector2i:
		return moves_to if not moves_with.is_empty() and has_flag.call(moves_with) else cell

	func is_present(has_flag: Callable) -> bool:
		return presence.is_open(has_flag) and (done_flag.is_empty() or not has_flag.call(done_flag))


var exits: Array[Exit] = []
var spots: Array[Spot] = []


## Spis z korzenia sceny mapy (przejścia i obiekty są jego bezpośrednimi dziećmi).
static func read(root: Node) -> MapInfo:
	var info := MapInfo.new()
	for child in root.get_children():
		if child is MapExit:
			var cells := Rect2i(Grid.to_cell(child.position) + child.area.position, child.area.size)
			info.exits.append(Exit.new(cells, child.target_map, child.open_flag, child.locked_dialogue != null))
		elif child is Interactable and child.talk != null:
			var spot := Spot.new(Grid.to_cell(child.position), child.talk, child.done_flag)
			spot.presence = FlagGate.new(child.appears_with, child.leaves_with) if child is Townsperson else FlagGate.new(child.appear_flag, "")
			if child is Townsperson:
				spot.moves_with = child.moves_with
				spot.moves_to = child.moves_to
			info.spots.append(spot)
	return info
