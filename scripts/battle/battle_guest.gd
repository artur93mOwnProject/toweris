class_name BattleGuest
extends Resource
## Ktoś, kto dołącza w środku walki z bossem i bije po swojemu (bez rozkazów gracza). Nie jest w drużynie: potwór
## goni tylko drużynę, a gość nie dostaje PD ani karty. Gdy drużyna padnie, walka jest przegrana mimo niego.

@export var stats: BattlerStats
@export var look: PackedScene  ## GuestFighter
@export var intro: Dialogue  ## po pierwszym ciosie
@export var farewell: Dialogue  ## po wygranej, zanim odejdzie


## Czym bije `foe`: pancerz rozbija ciosem, który to umie, a poza tym zwykły atak (null).
static func choose_skill(guest: Battler, foe: Battler) -> Skill:
	if not foe.has_guard_up():
		return null
	for skill in guest.skills.known:
		if skill.breaks_guard:
			return skill
	return null
