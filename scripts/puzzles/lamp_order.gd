class_name LampOrder
extends RefCounted
## Latarnie do zapalenia we właściwej kolejności: która jest następna i kiedy wszystko gaśnie.
## Stan to flagi fabularne `<prefiks>_<numer>`, więc zapisuje się razem z grą.

enum Result { LIT, SOLVED, WRONG, NOTHING }

var _prefix: String
var _count: int


func _init(prefix: String, count: int) -> void:
	_prefix = prefix
	_count = count


func flag(step: int) -> String:
	return "%s_%d" % [_prefix, step]


func solved_flag() -> String:
	return _prefix + "_solved"


## Ile latarni pali się już po kolei. `has_flag`: (flag) -> bool.
func lit_count(has_flag: Callable) -> int:
	var count := 0
	while count < _count and has_flag.call(flag(count)):
		count += 1
	return count


## Bohater zapala latarnię numer `step` (od 0). Zła kolejność gasi wszystkie.
func light(step: int, has_flag: Callable, set_flag: Callable, clear_flag: Callable) -> Result:
	var lit := lit_count(has_flag)
	if has_flag.call(solved_flag()) or step < lit:
		return Result.NOTHING
	if step > lit:
		for i in lit:
			clear_flag.call(flag(i))
		return Result.WRONG
	set_flag.call(flag(step))
	if step < _count - 1:
		return Result.LIT
	set_flag.call(solved_flag())
	return Result.SOLVED
