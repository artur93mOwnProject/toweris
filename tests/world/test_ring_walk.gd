extends TestCase
## Wspólne wyjście na plac egzaminu: rząd przed drzwiami, wejście w tej samej kolejności i zmiana na ringu.
## Na żadnym kroku dnia nikt nie stoi w dwóch miejscach naraz.

const WAKABA := preload("res://scenes/world/wakaba.tscn")
const GUILD := preload("res://scenes/world/guild.tscn")
const ARENA := preload("res://scenes/world/arena.tscn")
const DAY: Array[String] = ["wakaba_reached", "asebi_met", "suzu_calmed", "queue_moved", "exam_signed", "bell_watched", "bell_struck",
		"bell_rang", "ring_open", "ring_entered", "candidate_hammer_beaten", "ring_break", "candidate_archer_beaten", "leaves_seen", "asebi_joined",
		"exam_dawn", "labyrinth_open", "labyrinth_entered"]
const RING := Vector2i(22, 15)

var _guild: Node
var _arena: Node


func before_each() -> void:
	_guild = GUILD.instantiate()
	_arena = ARENA.instantiate()


func after_each() -> void:
	_guild.free()
	_arena.free()


func _people(map: Node, step: int) -> Dictionary:
	var has := func(flag: String) -> bool: return DAY.slice(0, step).has(flag)
	var found := {}
	for child in map.get_children():
		var person := child as Townsperson
		if person and FlagGate.new(person.appears_with, person.leaves_with).is_open(has):
			var moved: bool = not person.moves_with.is_empty() and has.call(person.moves_with)
			found[person.frames.resource_path] = person.moves_to if moved else Grid.to_cell(person.position)
	return found


## Grafiki wszystkich, którzy uderzają w dzwon.
func _candidates() -> Array[String]:
	var found: Array[String] = []
	for turn in (_guild.get_node("BellTrial") as BellTrial).turns:
		found.append((_guild.get_node(turn.person) as Townsperson).frames.resource_path)
	return found


func test_nobody_is_in_two_places() -> void:
	var wakaba := WAKABA.instantiate()
	for step in DAY.size() + 1:
		var seen := {}
		for map: Node in [wakaba, _guild, _arena]:
			for who: String in _people(map, step):
				if not _candidates().has(who):
					continue  # strażniczki i widownia mają wspólne grafiki
				assert_false(seen.has(who), "krok %d: %s jest na %s i %s" % [step, who.get_file(), seen.get(who, ""), map.name])
				seen[who] = map.name
	wakaba.free()


func test_everyone_from_the_line_enters_the_ring_square_in_the_same_order() -> void:
	var line := (_guild.get_node("LineUp") as LineUp).line
	var entrance := _arena.get_node("RingEntrance") as RingEntrance
	assert_eq(entrance.line.size(), line.size())
	for i in line.size():
		var inside := _guild.get_node(line[i]) as Townsperson
		var outside := _arena.get_node(entrance.line[i]) as Townsperson
		assert_eq(inside.frames, outside.frames, line[i])
		assert_eq(inside.leaves_with, outside.appears_with, "%s: znika z sali, gdy jest już na placu" % line[i])


func test_the_line_stands_on_free_floor() -> void:
	var line_up := _guild.get_node("LineUp") as LineUp
	var entrance := _arena.get_node("RingEntrance") as RingEntrance
	var steps := DAY.find("ring_open") + 1
	for i in line_up.line.size() + 1:
		for spot: Array in [[_guild, line_up.place(i)], [_arena, entrance.front + Vector2i.DOWN * entrance.gap * i]]:
			var map: Node = spot[0]
			var cell: Vector2i = spot[1]
			assert_true((map.get_node("Ground") as TileMapLayer).get_cell_source_id(cell) != -1, "%s %s: podłoga" % [map.name, cell])
			assert_eq((map.get_node("Obstacles") as TileMapLayer).get_cell_source_id(cell), -1, "%s %s: wolne" % [map.name, cell])
	assert_false(_people(_guild, steps).values().any(func(c: Vector2i) -> bool: return c.x == line_up.front.x), "nikt obcy nie stoi w rzędzie")


func test_one_rival_at_a_time_on_the_ring() -> void:
	var hammer := (_arena.get_node("WakabaHammer") as Townsperson).frames.resource_path
	var hood := (_arena.get_node("ArenaRedHood") as Townsperson).frames.resource_path
	for flag: String in ["ring_open", "candidate_hammer_beaten"]:
		var people := _people(_arena, DAY.find(flag) + 1)
		assert_eq(people[hammer], RING, flag)
		assert_true(people[hood] != RING, flag)
	var after_break := _people(_arena, DAY.find("ring_break") + 1)
	assert_true(after_break[hammer] != RING)
	assert_eq(after_break[hood], RING)


func test_door_to_the_ring_opens_only_after_the_trial() -> void:
	var exit := _guild.get_node("ExitArena") as MapExit
	assert_eq(exit.open_flag, "ring_open")
	assert_true(exit.locked_dialogue != null, "strażniczka mówi, dlaczego zamknięte")
	var door := _guild.get_node("ArenaDoor") as Door
	assert_eq(Grid.to_cell(door.position), Grid.to_cell(exit.position))
	assert_eq(door.width, exit.area.size.x)
