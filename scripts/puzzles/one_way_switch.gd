class_name OneWaySwitch
extends SwitchObject
## Dźwignia, która po pociągnięciu zostaje przestawiona na zawsze (np. skrót do wejścia).


func has_action(context: TalkContext) -> bool:
	return not is_switched() and super(context)


func use() -> bool:
	return is_switched() or super()
