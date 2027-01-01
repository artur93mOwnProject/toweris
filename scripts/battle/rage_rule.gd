class_name RageRule
extends RefCounted
## Kiedy boss wpada w szał i co to zmienia (bez sceny, do testów). Korzystają z tego Battle i BattleSim.

var rage: BossRage
var raging := false
var _boss: Battler


## Boss nie padnie, zanim wpadnie w szał: jeden potężny cios nie pominie drugiej części walki.
func _init(boss: Battler) -> void:
	_boss = boss
	rage = boss.stats.rage
	boss.hp_floor = floori(boss.max_hp() * rage.below)
	if boss.charge:
		boss.charge.gets_up_fast = rage.gets_up_fast


## Ranny boss od razu wpada w szał (raz) i przerywa szykowany cios; true = właśnie teraz.
## Przełamany zostaje przełamany, żeby następny cios nadal bolał.
func check() -> bool:
	if raging or not _boss.is_alive() or _boss.hp > _boss.max_hp() * rage.below:
		return false
	raging = true
	_boss.hp_floor = 1 if rage.finisher else 0
	if _boss.charge:
		_boss.charge.charging = false
		if rage.finisher:
			_boss.charge.only(rage.finisher)
		elif not rage.moves.is_empty():
			_boss.charge.switch_to(rage.moves)
	return true


## Czy boss, szykując mocny cios, zdąży jeszcze zwyczajnie uderzyć.
func gores_while_charging() -> bool:
	return raging and rage.gores
