class_name DuoDiscovery
extends RefCounted
## Odkrycie wspólnej techniki (DuoStrike): krótka rozmowa, flaga `duo_strike_known` i scena nowej umiejętności (SkillReveal).
## Użycie na mapie, np. po walce ze strażnikiem: await DuoDiscovery.present(self). Drugi raz nic nie robi.

const WORDS := preload("res://data/dialogues/duo_discovery.tres")


static func present(parent: Node) -> void:
	if Game.has_flag(DuoStrike.KNOWN_FLAG):
		return
	await DialogueService.play(WORDS)
	Game.set_flag(DuoStrike.KNOWN_FLAG)
	parent.get_tree().paused = true  # świat czeka, aż gracz zamknie scenę
	await SkillReveal.present(parent, DuoStrike.SKILL)
	parent.get_tree().paused = false
