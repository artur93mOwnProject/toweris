extends TestCase
## Testy FlagGate: warunek „flaga wymagana ustawiona, flaga blokująca nie”.

var _flags: Array[String] = []


func _has(flag: String) -> bool:
	return _flags.has(flag)


func test_empty_gate_is_open() -> void:
	assert_true(FlagGate.new().is_open(_has))


func test_requires_flag() -> void:
	var gate := FlagGate.new("appeared")
	assert_false(gate.is_open(_has), "bez flagi")
	_flags.append("appeared")
	assert_true(gate.is_open(_has), "z flagą")


func test_blocks_flag_closes_gate() -> void:
	var gate := FlagGate.new("appeared", "defeated")
	_flags.append("appeared")
	assert_true(gate.is_open(_has), "pojawił się, nie pokonany")
	_flags.append("defeated")
	assert_false(gate.is_open(_has), "pokonany")


func test_blocks_flag_without_requires() -> void:
	var gate := FlagGate.new("", "defeated")
	assert_true(gate.is_open(_has))
	_flags.append("defeated")
	assert_false(gate.is_open(_has))
