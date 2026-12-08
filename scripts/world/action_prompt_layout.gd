class_name ActionPromptLayout
extends RefCounted
## Miejsce dymka z klawiszem akcji: obok obiektu, po stronie przeciwnej do bohatera, na wysokości jego góry.

const GAP := 2


## Lewy górny róg dymka względem obiektu. `facing`: w którą stronę patrzy bohater.
static func position(bounds: Rect2, size: Vector2, facing: Vector2i) -> Vector2:
	var x := bounds.position.x - GAP - size.x if facing == Vector2i.LEFT else bounds.end.x + GAP
	return Vector2(x, bounds.position.y).floor()
