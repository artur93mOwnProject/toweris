extends TestCase


func test_safe_steps_never_start_a_battle() -> void:
	var rules := EncounterRules.new(8, 1.0)
	for i in 8:
		assert_false(rules.step(0.0), "krok %d" % (i + 1))
	assert_true(rules.step(0.0))


func test_after_safe_steps_the_roll_decides() -> void:
	var rules := EncounterRules.new(0, 0.06)
	assert_false(rules.step(0.06))
	assert_true(rules.step(0.059))


func test_battle_starts_counting_again() -> void:
	var rules := EncounterRules.new(2, 1.0)
	rules.step(0.0)
	rules.step(0.0)
	assert_true(rules.step(0.0))
	assert_false(rules.step(0.0))


func test_weights_pick_the_entry() -> void:
	var table := _table([_entry(3), _entry(1)])
	assert_eq(table.total_weight(), 4)
	assert_eq(table.entry_at(2), table.entries[0])
	assert_eq(table.entry_at(3), table.entries[1])
	assert_eq(table.entry_at(4), null)


func test_group_size_stays_in_range() -> void:
	var entry := _entry(1)
	entry.min_count = 1
	entry.max_count = 2
	var table := _table([entry])
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var sizes := {}
	for i in 40:
		sizes[table.pick_group(rng).size()] = true
	assert_eq(sizes.keys().size(), 2)
	assert_true(sizes.has(1) and sizes.has(2))


func test_disabled_random_battles_never_start() -> void:
	var node := _node(false)
	node.force_next()
	for i in 20:
		assert_true(node.step().is_empty())
	node.free()


func test_forced_step_starts_one_battle() -> void:
	var node := _node(true)
	node.force_next()
	assert_false(node.step().is_empty())
	assert_true(node.step().is_empty(), "po walce znów bezpieczne kroki")
	node.free()


func test_region_table_has_monsters() -> void:
	var table: EncounterTable = load("res://data/encounters/region_1.tres")
	assert_eq(table.safe_steps, 8)
	assert_true(absf(table.chance - 0.06) < 0.0001)
	assert_eq(table.total_weight(), 100, "wagi to procenty")
	assert_true(table.entries.any(func(e: EncounterEntry) -> bool: return not e.companions.is_empty()), "są mieszane grupy")
	for entry in table.entries:
		for scene: PackedScene in [entry.monster] + entry.companions:
			var monster: Node = scene.instantiate()
			assert_true(monster is Monster and (monster as Monster).stats != null, monster.name)
			monster.free()
		assert_true(entry.min_count >= 1 and entry.max_count + entry.companions.size() <= Battle.MAX_PARTY)


func test_companions_join_the_group() -> void:
	var entry := _entry(1)
	entry.companions = [load("res://scenes/monsters/boar.tscn")] as Array[PackedScene]
	var group := _table([entry]).pick_group(RandomNumberGenerator.new())
	assert_eq(group, [entry.monster, entry.companions[0]] as Array[PackedScene])


func test_monster_spots_are_free_cells_ahead_of_the_hero() -> void:
	var spots := EncounterSpots.find(Vector2i(10, 10), Vector2i.RIGHT, 2,
			func(c: Vector2i) -> bool: return c != Vector2i(12, 10))
	assert_eq(spots.size(), 2)
	assert_ne(spots[0], spots[1])
	for spot in spots:
		assert_ne(spot, Vector2i(12, 10))
		assert_true(spot.x > 10, "przed bohaterem: %s" % spot)


func test_monster_spots_fall_back_when_nothing_is_free() -> void:
	var spots := EncounterSpots.find(Vector2i.ZERO, Vector2i.UP, 2, func(_c: Vector2i) -> bool: return false)
	assert_eq(spots, [Vector2i.UP, Vector2i.UP] as Array[Vector2i])


func _entry(weight: int) -> EncounterEntry:
	var entry := EncounterEntry.new()
	entry.weight = weight
	entry.monster = load("res://scenes/monsters/slime.tscn")
	return entry


func _table(entries: Array) -> EncounterTable:
	var table := EncounterTable.new()
	table.entries.assign(entries)
	return table


func _node(enabled: bool) -> RandomEncounters:
	var node := RandomEncounters.new()
	node.table = _table([_entry(1)])
	node.is_enabled = func() -> bool: return enabled
	node.reset()
	return node
