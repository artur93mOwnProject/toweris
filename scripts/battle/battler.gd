class_name Battler
extends RefCounted
## Uczestnik walki w trakcie gry: statystyki + aktualne HP (HP drużyny zostaje między walkami).

var stats: BattlerStats
var hp: int


func _init(s: BattlerStats) -> void:
	stats = s
	hp = s.max_hp


func display_name() -> String:
	return stats.display_name


func is_alive() -> bool:
	return hp > 0


func roll_attack(rng: RandomNumberGenerator) -> int:
	return rng.randi_range(stats.attack_min, stats.attack_max)


func take_damage(amount: int) -> void:
	hp = maxi(hp - amount, 0)


func heal_full() -> void:
	hp = stats.max_hp
