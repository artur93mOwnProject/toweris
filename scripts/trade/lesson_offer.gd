class_name LessonOffer
extends Offer
## Nauka jednej umiejętności u nauczyciela. Poznana od razu trafia w wolne miejsce kwiatu (Battler.learn).

const KNOWN := "TEACH_KNOWN"
const TOO_EARLY := "TEACH_TOO_EARLY"

var skill: Skill
var _student: Battler


func _init(lesson: Skill, cost: int, student: Battler) -> void:
	super(cost)
	skill = lesson
	_student = student


func title() -> String:
	return tr(skill.display_name)


func info() -> String:
	return "%s\n%s" % [tr(skill.description), tr("SKILL_COST") % skill.sp_cost]


func done_text() -> String:
	return tr("BATTLE_LEARNED") % [_student.display_name(), title()]


func _blocked() -> String:
	if _student.skills.known.has(skill):
		return KNOWN
	return "" if _student.can_learn(skill) else TOO_EARLY


func _deliver() -> void:
	_student.learn(skill)
