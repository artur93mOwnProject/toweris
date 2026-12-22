class_name Teacher
extends Trader
## Nauczyciel: umiejętności za złoto i cofanie punktów rozwoju (cena rośnie z poziomem).

@export var lessons: Array[Lesson] = []
@export var respec_price_per_level := 0


func offers(buyer: Battler, _inventory: Inventory, _is_equipped: Callable) -> Array[Offer]:
	var result: Array[Offer] = []
	for lesson in lessons:
		result.append(LessonOffer.new(lesson.skill, lesson.price, buyer))
	result.append(RespecOffer.new(respec_price_per_level * buyer.level, buyer))
	return result
