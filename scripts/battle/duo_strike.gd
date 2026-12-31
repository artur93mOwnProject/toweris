class_name DuoStrike
extends RefCounted
## Zapylanie krzyżowe: wspólna technika dwóch bohaterów (Skill.partner), bez sceny, do testów. Ogień bohatera podpala
## Znak ciernia Asebiego. Potrzeba wroga ze Znakiem i partnera, który stoi, nie jest oplątany ani unieruchomiony i ma SP.
## Znak spala się przy ciosie, cios zawsze trafia i liczy się jak trafienie obu (TeamRules).

const KNOWN_FLAG := "duo_strike_known"  ## od tej flagi bohater umie technikę (Game.gather_party)
const SKILL := preload("res://data/skills/burning_thorn.tres")


## Uczy techniki pierwszego bohatera, gdy ktoś ustawił flagę, a partner jest w drużynie.
static func teach(party: Array[Battler], has_flag: Callable) -> void:
	if not party.is_empty() and has_flag.call(KNOWN_FLAG) and partner_of(SKILL, party):
		party[0].learn(SKILL)


static func partner_of(skill: Skill, party: Array[Battler]) -> Battler:
	for member in party:
		if skill.partner and member.stats == skill.partner:
			return member
	return null


## Czego brakuje poza SP i bronią używającego (to sprawdza SkillCheck).
static func missing(skill: Skill, party: Array[Battler], enemies: Array[Battler]) -> SkillCheck.Missing:
	if skill.partner == null:
		return SkillCheck.Missing.NONE
	var partner := partner_of(skill, party)
	if partner == null or not TeamRules.free_heroes(party).has(partner) or partner.status.has(StatusSet.Kind.SNARED):
		return SkillCheck.Missing.PARTNER
	if partner.sp < skill.partner_sp:
		return SkillCheck.Missing.PARTNER_SP
	return SkillCheck.Missing.NONE if not targets(skill, enemies).is_empty() else SkillCheck.Missing.MARK


## W kogo z `enemies` wolno uderzyć: wspólną techniką tylko w stojących ze Znakiem ciernia.
static func targets(skill: Skill, enemies: Array[Battler]) -> Array[Battler]:
	var standing := BattleRules.standing(enemies)
	if skill == null or skill.partner == null:
		return standing
	return standing.filter(func(b: Battler) -> bool: return b.status.has(StatusSet.Kind.MARKED))


## Cios we dwóch (SP bohatera płaci się osobno, jak zawsze): partner dokłada swoje SP, a Znak się spala.
static func strike(user: Battler, target: Battler, skill: Skill, party: Array[Battler], rng: RandomNumberGenerator) -> StrikeResult:
	var partner := partner_of(skill, party)
	partner.sp = maxi(partner.sp - skill.partner_sp, 0)
	TeamRules.note_hit(partner, target)
	var result := BattleRules.strike(user, target, skill, rng)
	if not result.blocked:
		target.status.remove(StatusSet.Kind.MARKED)
	return result
