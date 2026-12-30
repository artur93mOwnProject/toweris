extends TestCase
## Dzwon odzywa się dopiero, gdy bohater odejdzie (WalkAwayMoment): od której kratki, po jakiej fladze i tylko raz.

const GUILD := preload("res://scenes/world/guild.tscn")

var _flags := {}
var _moment: WalkAwayMoment


func before_each() -> void:
	_flags.clear()
	_moment = WalkAwayMoment.new()
	_moment.spot = Vector2i(5, 5)
	_moment.needs_flag = "struck"
	_moment.sets_flag = "rang"


func after_each() -> void:
	_moment.free()


func _has(flag: String) -> bool:
	return _flags.has(flag)


func test_waits_until_the_hero_walks_away() -> void:
	assert_false(_moment.is_due(Vector2i(5, 9), _has), "nikt jeszcze nie uderzył")
	_flags["struck"] = true
	assert_false(_moment.is_due(Vector2i(6, 7), _has), "stoi przy dzwonie")
	assert_true(_moment.is_due(Vector2i(5, 8), _has))
	assert_true(_moment.is_due(Vector2i(2, 5), _has))
	_flags["rang"] = true
	assert_false(_moment.is_due(Vector2i(5, 9), _has), "tylko raz")


## Bohater nie wyjdzie z sali ani nie dojdzie do lady, zanim dzwon się odezwie.
func test_bell_rings_before_the_counter_and_the_doors() -> void:
	var guild := GUILD.instantiate()
	var bell := guild.get_node("BellRang") as WalkAwayMoment
	_flags["bell_struck"] = true
	for child in guild.get_children():
		if child is MapExit:
			for x in child.area.size.x:
				assert_true(bell.is_due(Grid.to_cell(child.position) + Vector2i(x, 0), _has), child.name)
	var clerk := guild.get_node("WakabaClerk") as Interactable
	for offset in clerk.reach_cells:
		assert_true(bell.is_due(Grid.to_cell(clerk.position) + offset + Vector2i.DOWN, _has), "lada")
	guild.free()
