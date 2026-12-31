extends RefCounted
## Rozsądny gracz do play_test.gd (komenda `team`): czyta zamiary i odpowiada na każdy inaczej, tak jak TeamSim.SMART,
## ale naciska prawdziwe klawisze w kwiecie walki. Bez typu Battle, bo skrypt startuje przed autoloadami.

const SKILLS := 1  ## tyle razy w prawo od Ataku na płatek Umiejętności
const DEFEND := 2
const DRINK_BELOW := 0.4

var _battle: Node
var _menu: Node
var _member: Battler
var _enemies: Array = []
var _party: Array = []


## Co zrobić teraz: `keys` do otwarcia i potwierdzenia wyboru w kwiecie oraz `target` (null = bez celu).
func decide(battle: Node, menu: Node) -> Dictionary:
	_battle = battle
	_menu = menu
	_member = menu.get("_member")
	_party = battle.get("_party")
	_enemies = battle.get("_enemies").filter(func(b: Battler) -> bool: return b.is_alive())
	var grip: RefCounted = battle.get("_grip")
	var threat := _threat()
	if threat and threat.charge.move.is_answered_by_brace():
		return {keys = _right(DEFEND), target = null, why = "Obrona"}
	if grip:
		return {keys = _right(0), target = grip.get("roots"), why = "zrywa korzenie"}
	var target := _target()
	if target.is_charging() and (target.charge.move.breaks_on_both or target.charge.move.breaks_on_ranged):
		var fire := _skill(&"ember_slash", target) if _member == _party[0] else {}
		return fire if fire else {keys = _right(0), target = target, why = "przerywa"}
	for name: StringName in [&"burning_thorn", &"thorn_mark", &"numbing_needles", &"cleave"]:
		var plan := _skill(name, target)
		if plan:
			return plan
	if _member.crux and _member.crux.is_full():
		return {keys = ["crux"] as Array[String], target = target, why = "Crux"}
	return {keys = _right(0), target = target, why = "atak"}


## Umiejętność z listy, jeśli postać może jej teraz użyć i ma to sens; inaczej pusty słownik.
func _skill(name: StringName, target: Battler) -> Dictionary:
	var list := FlowerChoices.skills(_member)
	var skill: Skill = load("res://data/skills/%s.tres" % name)
	var index := list.find(skill)
	if index < 0 or _menu.call("_missing", skill) != SkillCheck.Missing.NONE:
		return {}
	if name == &"thorn_mark" and target.status.has(StatusSet.Kind.MARKED) or name == &"numbing_needles" and target.status.has(StatusSet.Kind.WEAKENED):
		return {}
	if skill.partner and not target.status.has(StatusSet.Kind.MARKED):
		return {}
	var keys := _right(SKILLS)
	for i in index:
		keys.append("move_down")
	keys.append("ui_accept")
	return {keys = keys, target = target, why = name}


func _right(times: int) -> Array[String]:
	var keys: Array[String] = []
	for i in times:
		keys.append("move_right")
	keys.append("ui_accept")
	return keys


func _threat() -> Battler:
	for enemy: Battler in _enemies:
		if enemy.is_charging() and (enemy.charge.target == _member or enemy.charge.move.hits_all):
			return enemy
	return null


func _target() -> Battler:
	for enemy: Battler in _enemies:
		if enemy.is_charging() and (enemy.charge.move.breaks_on_both or enemy.charge.move.breaks_on_ranged):
			return enemy
	for enemy: Battler in _enemies:
		if enemy.is_broken():
			return enemy
	return _enemies[0]
