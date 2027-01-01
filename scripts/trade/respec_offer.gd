class_name RespecOffer
extends Offer
## Cofnięcie punktów rozwoju: wszystkie rangi wracają na 0, punkty do wydania od nowa.

const NOTHING := "TEACH_NOTHING"
const ICON := preload("res://assets/ui/skills/reset_points.png")

var _student: Battler


func _init(cost: int, student: Battler) -> void:
	super(cost)
	_student = student


func title() -> String:
	return tr("TEACH_RESET")


func icon() -> Texture2D:
	return ICON


func info() -> String:
	return tr("TEACH_RESET_DESC") % _student.skills.spent_points()


func done_text() -> String:
	return tr("TEACH_RESET_DONE") % _student.skill_points


func _blocked() -> String:
	return "" if _student.skills.spent_points() > 0 else NOTHING


func _deliver() -> void:
	_student.skill_points += _student.skills.reset_ranks()
