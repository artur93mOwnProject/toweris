class_name Teacher
extends Trader
## Nauczyciel: umiejętności za złoto i cofanie punktów rozwoju (cena rośnie z poziomem).

@export var lessons: Array[Lesson] = []
@export var respec_price_per_level := 0


func offers(party: Array[Battler], _inventory: Inventory) -> Array[Offer]:
	var buyer := party[0]
	var result: Array[Offer] = []
	for lesson in lessons:
		result.append(LessonOffer.new(lesson.skill, lesson.price, buyer))
	result.append(RespecOffer.new(respec_price_per_level * buyer.level, buyer))
	return result
