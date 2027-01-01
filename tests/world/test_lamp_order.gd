extends TestCase
## Latarnie w kolejności: zapalają się po kolei, zła gasi wszystkie, komplet otwiera schowek.

var _flags := {}
var _order := LampOrder.new("t", 3)


func before_each() -> void:
	_flags = {}


func test_right_order_solves() -> void:
	assert_eq(_light(0), LampOrder.Result.LIT)
	assert_eq(_light(1), LampOrder.Result.LIT)
	assert_eq(_light(2), LampOrder.Result.SOLVED)
	assert_true(_flags.has("t_solved"))
	assert_eq(_light(0), LampOrder.Result.NOTHING)


func test_wrong_lamp_puts_all_out() -> void:
	_light(0)
	assert_eq(_light(2), LampOrder.Result.WRONG)
	assert_eq(_flags.size(), 0)


func test_lit_lamp_stays_lit() -> void:
	_light(0)
	assert_eq(_light(0), LampOrder.Result.NOTHING)
	assert_eq(_flags.size(), 1)


func _light(step: int) -> LampOrder.Result:
	return _order.light(step, func(flag: String) -> bool: return _flags.has(flag),
			func(flag: String) -> void: _flags[flag] = true, func(flag: String) -> void: _flags.erase(flag))
