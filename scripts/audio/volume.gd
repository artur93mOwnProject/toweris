class_name Volume
extends RefCounted
## Głośność w krokach 0–10 (menu System): 0 = cisza, 10 = pełna. Ucho słyszy nieliniowo, stąd kwadrat.

const MAX := 10
const DEFAULT := 7


static func clamped(value: int) -> int:
	return clampi(value, 0, MAX)


static func to_linear(value: int) -> float:
	var share := float(clamped(value)) / MAX
	return share * share
