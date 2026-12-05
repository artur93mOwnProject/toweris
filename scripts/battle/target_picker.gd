class_name TargetPicker
extends RefCounted
## Wybór celu ciosu bez sceny (do testów): kursor po stojących potworach w podanej kolejności
## (np. od lewej na ekranie), pokonanych przeskakuje, z końca wraca na początek i odwrotnie.
## Przy jednym stojącym potworze wybierać nie trzeba (needs_choice).

var _targets: Array[Battler]
var _index := -1  # -1 = nikt nie stoi


func _init(targets: Array[Battler]) -> void:
	_targets = targets.duplicate()
	_index = _targets.find_custom(func(b: Battler) -> bool: return b.is_alive())


## Wskazany cel; null = nikt nie stoi.
func current() -> Battler:
	return _targets[_index] if _index >= 0 else null


## Czy jest z czego wybierać (więcej niż jeden stojący potwór).
func needs_choice() -> bool:
	return BattleRules.standing(_targets).size() > 1


## Przesuwa kursor o `step` (+1 dalej, -1 wstecz) na najbliższy stojący cel, w kółko.
func move(step: int) -> void:
	if _index < 0 or step == 0:
		return
	var direction := signi(step)
	for i in range(1, _targets.size() + 1):
		var next := posmod(_index + direction * i, _targets.size())
		if _targets[next].is_alive():
			_index = next
			return
