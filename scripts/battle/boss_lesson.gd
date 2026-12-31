class_name BossLesson
extends RefCounted
## Przegrana z bossem też czegoś uczy (BattlerStats.lesson_xp): słabsza drużyna dostaje trochę PD, więc nikt tu nie utknie.
## Od poziomu `lesson_below` nauki już nie ma i liczy się tylko to, jak się gra. Odpowiednik TrialLesson z prób kandydatów.


static func xp_for(boss: BattlerStats, level: int) -> int:
	return boss.lesson_xp if level < boss.lesson_below else 0


## Daje nauczkę całej drużynie (tej, która wraca na mapę).
static func teach(party: Array[Battler], xp: int) -> void:
	if xp <= 0:
		return
	for member in party:
		member.gain_xp(xp)
