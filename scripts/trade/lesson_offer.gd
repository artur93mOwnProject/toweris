class_name LessonOffer
extends Offer
## Nauka jednej umiejętności u nauczyciela. Poznana od razu trafia w wolne miejsce kwiatu (Battler.learn).

const KNOWN := "TEACH_KNOWN"
const TOO_EARLY := "TEACH_TOO_EARLY"
const OTHER_BLOOM := "TEACH_OTHER_BLOOM"  ## umiejętność żywiołu, którego bloom ucznia nie ma

var skill: Skill
var _student: Battler


func _init(lesson: Skill, cost: int, student: Battler) -> void:
	super(cost)
	skill = lesson
	_student = student


func title() -> String:
	return tr(skill.display_name)


func icon() -> Texture2D:
	return skill.icon


func tint() -> Color:
	return Petal.COLORS[skill.petal]


func subtitle() -> String:
	return "%s, %s" % [tr(Petal.NAMES[skill.petal]), tr("SKILL_COST") % skill.sp_cost]


func teaches() -> Skill:
	return skill


func info() -> String:
	var lines := PackedStringArray()
	for line in [SkillInfo.damage_text(_student, skill), SkillInfo.traits_text(skill), tr(skill.description)]:
		if line != "":
			lines.append(line)
	return "\n".join(lines)


func done_text() -> String:
	return tr("BATTLE_LEARNED") % [_student.display_name(), title()]


func _blocked() -> String:
	if _student.skills.known.has(skill):
		return KNOWN
	if not _student.suits_bloom(skill):
		return OTHER_BLOOM
	return "" if _student.can_learn(skill) else TOO_EARLY


func _deliver() -> void:
	_student.learn(skill)
