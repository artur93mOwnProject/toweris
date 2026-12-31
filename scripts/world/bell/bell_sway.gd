class_name BellSway
extends RefCounted
## Kołysanie dzwonu po uderzeniu: kolejne klatki obrazu bell_sway.png (skrajne lewo ... skrajne prawo), coraz mniejsze wychylenie.

const REST := 2  ## klatka, w której dzwon wisi prosto
const SWING_STEPS := 2  ## tyle wahnięć na każdy stopień siły


static func frames(power: int) -> Array[int]:
	var result: Array[int] = []
	var swings := power * SWING_STEPS
	for i in swings:
		var side := 1 if i % 2 == 0 else -1
		var wide := i < swings / 2 and power > 1
		result.append(REST + side)
		if wide:
			result.append_array([REST + side * 2, REST + side])
		result.append(REST)
	return result
