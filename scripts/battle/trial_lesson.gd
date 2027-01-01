class_name TrialLesson
extends RefCounted
## Przegrana próba kandydata czegoś uczy: słabszy bohater dostaje trochę PD, więc na egzaminie nie da się utknąć.
## Od poziomu, na który próby są ustawione, nauki już nie ma (wtedy liczy się tylko to, jak się gra).

const XP := 25
const ENOUGH_LEVEL := 7


static func xp_for(level: int) -> int:
	return XP if level < ENOUGH_LEVEL else 0
