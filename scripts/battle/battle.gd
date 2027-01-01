class_name Battle
extends CanvasLayer
## Walka turowa na mapie: prowadzi rundy i sekwencje ciosów. Reguły (koniec walki, cele, PD) są w BattleRules,
## to, co dzieje się na mapie (wybiegnięcie na arenę, biegi, tło, kamera, powrót), w BattleStage, a to, co
## widać na ekranie (kwiat komend, karty drużyny, znaczniki potworów, kolejka tur, komunikaty), w BattleHud.
## Atak: postać doskakuje do celu, uderza i wraca. Po walce wszyscy wracają na swoje kratki.
## Ekwipunek otwiera ekran zmiany broni; zmiana zużywa turę, wyjście bez zmiany wraca do kwiatu.
## Przedmioty: mikstura albo kamień rzucany w potwora (ItemUse) zużywa turę. Wygrana daje PD i złoto do portfela.
## Potwór z pancerzem (Guard) odbija zwykłe ataki; cios rozbijający pancerz go rozbija, a pancerz
## po kilku rundach odrasta. Pierwsze odbicie może nauczyć bohatera takiego ciosu (BattlerStats.guard_lesson).
## Użycie: add_child(battle); battle.stage_on(...); battle.start(party, enemies); var result: Result = await battle.finished
## Pierwsza walka w grze może dostać podpowiedzi (dialogi): przed pierwszym wyborem i po zwycięstwie.

signal finished(result: Result)

enum Result { WON, LOST, FLED }

const SAPLING_LOOK: SkillLook = preload("res://data/skills/sapling.tres").look  ## sadzonka wyrasta też przy swoim ciosie
const MAX_PARTY := 4
const DASH_SPEED := 520.0  ## doskok do celu przy ataku
const DASH_GAP := 22.0  ## atakujący staje tyle pikseli przed celem
const DASH_GAP_VERTICAL := 36.0  ## w pionie dalej, bo sylwetki są wyższe niż szersze
const SKILL_SHAKE := 2  ## umiejętność trzęsie kamerą (piksele)
const RAGE_SHAKE := 4
const AFTER_HIT := 0.25  ## chwila po trafieniu, zanim atakujący wróci
const END_DELAY := 1.0
const MESSAGE_TIME := 1.2
const WARNING_TIME := 1.8  ## zapowiedź mocnego ciosu wisi dłużej, żeby zdążyć przeczytać
const HINT_TIME := 3.0  ## podpowiedź, jak na niego odpowiedzieć, jest najdłuższa
const DUO_SHAKE := 4
const STATUS_TEXT := {  ## komunikat po nałożeniu efektu
	StatusSet.Kind.POWER_UP: "BATTLE_POWER_UP",
	StatusSet.Kind.WEAKENED: "BATTLE_WEAKENED",
	StatusSet.Kind.MARKED: "BATTLE_MARKED",
	StatusSet.Kind.PROTECTED: "BATTLE_PROTECTED",
	StatusSet.Kind.COUNTER: "BATTLE_COUNTER_READY",
	StatusSet.Kind.SNARED: "BATTLE_SNARED",
	StatusSet.Kind.SAPLING: "BATTLE_SAPLING_PLANTED",
	StatusSet.Kind.FLAME_SHIELD: "BATTLE_FLAME_SHIELD",
	StatusSet.Kind.BURNING: "BATTLE_BURNING",
}
const AFFINITY_TEXT := {  ## komunikat po trafieniu w słabość albo odporność
	Element.Affinity.WEAK: "BATTLE_WEAK",
	Element.Affinity.RESIST: "BATTLE_RESIST",
}

## Plecak drużyny (mikstury i bronie do zmiany w walce); ustaw przed start(). null = Przedmioty
## i Ekwipunek zamknięte.
var inventory: Inventory
var spar: Spar  ## walka na próbę: przegrana nic nie kosztuje (null = zwykła walka)
## Portfel drużyny na złoto za wygraną (Game.wallet).
var wallet := Wallet.new()
## Co drużyna wie o słabościach potworów (Game.bestiary); trafienie żywiołem dopisuje wiedzę.
var bestiary := Bestiary.new()

var _party: Array[Battler] = []
var _enemies: Array[Battler] = []
var _can_flee := true
var _failed_flees := 0
var _explained: Array[EnemyMove] = []  # podpowiedź do każdego mocnego ciosu raz na walkę
var _hud: BattleHud  # kwiat, karty, znaczniki, kolejka tur i komunikaty
var _stage: BattleStage  # postacie, arena, tło i kamera na mapie
var _effects: BattleEffects
var _rage: RageRule  # druga część walki, tylko z bossem, który ma BattlerStats.rage
var _guests: Array[Battler] = []  # kto dołączył w trakcie (BattleGuest); nie należy do drużyny
var _grip: RootGrip  # korzenie strażnika trzymające bohatera, null = nikogo
var _intro_hint: Dialogue
var _victory_hint: Dialogue
var _rng := RandomNumberGenerator.new()
var _over := false  # rozstrzygnięta: muzyka walki milknie


func _ready() -> void:
	add_to_group("battles")  # DialogueService pokazuje wtedy dialogi u góry
	_rng.randomize()


## Gdzie toczy się walka: `world` to korzeń mapy, `heroes` i `monsters` to postacie na mapie
## (kolejno jak w drużynie i wśród wrogów; brakujących bohaterów scena stawia sama, BattlerStats.fighter); `can_stand`: (cell: Vector2i) -> bool, gdzie wolno stanąć;
## `can_flee` = false przy zasadzce i bossie.
func stage_on(world: Node2D, heroes: Array[Hero], monsters: Array[Monster], can_stand: Callable, can_flee := true) -> void:
	_can_flee = can_flee
	_stage = BattleStage.new()
	_stage.name = "Stage"
	add_child(_stage)
	_stage.place(world, heroes, monsters, can_stand)


## `intro_hint` i `victory_hint` (opcjonalne): podpowiedzi samouczka w pierwszej walce.
func start(party: Array[Battler], enemies: Array[Battler], intro_hint: Dialogue = null, victory_hint: Dialogue = null) -> void:
	assert(party.size() <= MAX_PARTY, "Drużyna może mieć najwyżej %d bohaterów" % MAX_PARTY)
	assert(_stage != null, "Najpierw stage_on() z postaciami z mapy")
	_party = party
	_enemies = enemies
	for battler in party + enemies:
		battler.crux.reset()  # Crux ładuje się od nowa w każdej walce
		battler.status.clear()
	_intro_hint = intro_hint
	_victory_hint = victory_hint
	_build()
	_run()


## Nastrój muzyki: zwykła walka, boss albo już po wszystkim.
func mood() -> Soundtrack.Mood:
	if _over:
		return Soundtrack.Mood.OVER
	var boss := _enemies.any(func(e: Battler) -> bool: return e.stats.is_boss)
	return Soundtrack.Mood.BOSS if boss else Soundtrack.Mood.NORMAL


## Czy któryś żywy potwór ma cały pancerz (test w grze wybiera wtedy cios rozbijający).
func enemy_guard_up() -> bool:
	return _enemies.any(func(e: Battler) -> bool: return e.is_alive() and e.has_guard_up())


# --- Przebieg walki ---

func _run() -> void:
	await _stage.enter()
	var names := ", ".join(_enemies.map(func(e: Battler) -> String: return e.display_name()))
	await _hud.say(tr("BATTLE_APPEARS") % names, 1.0)
	await DialogueService.play(_intro_hint)  # pusty = nic
	while true:
		await _regrow_guards()
		for battler in TurnOrder.round(_side(), _enemies):
			if not battler.is_alive():
				continue  # padł wcześniej w tej rundzie
			_show_turn(battler)
			if _grip and _grip.held == battler:
				await _struggle()
			elif battler.status.has(StatusSet.Kind.SNARED):
				await _hud.say(tr("BATTLE_SNARE_HELD") % battler.display_name(), MESSAGE_TIME)
			elif _enemies.has(battler):
				await _enemy_turn(battler)
			elif _guests.has(battler):
				await _guest_turn(battler)
			elif await _hero_turn(battler):
				await _end(Result.FLED)
				return
			await _end_turn(battler)
			if _grip and _grip.is_over(_party):
				await _loosen_roots()
			var outcome := BattleRules.outcome(_party, _enemies)
			if outcome != BattleRules.Outcome.ONGOING:
				await _end(Result.WON if outcome == BattleRules.Outcome.WON else Result.LOST)
				return
			if _rage and _rage.check():
				await _enrage()


## Drużyna i sojusznicy, którzy dołączyli w trakcie walki.
func _side() -> Array[Battler]:
	var side: Array[Battler] = []
	side.append_array(_party)
	side.append_array(_guests)
	return side


## Boss wpada w szał, a czasem ktoś wtedy przychodzi z pomocą: wbiega, od razu uderza i dopiero potem mówi.
func _enrage() -> void:
	var boss := _enemies[0]
	_stage.raging = true
	_refresh()
	Sound.play(&"warning")
	_effects.shake(RAGE_SHAKE)
	await _hud.say(tr(_rage.rage.announce) % boss.display_name(), WARNING_TIME)
	var ally := _rage.rage.guest
	if ally == null:
		return
	var guest := Battler.newcomer(ally.stats)
	Sound.play(&"dodge")
	await _stage.join(guest, ally.look.instantiate() as GuestFighter)
	_guests.append(guest)
	await _guest_turn(guest)
	await DialogueService.play(ally.intro)


## Sojusznik bije bossa po swojemu, gracz nim nie kieruje.
func _guest_turn(guest: Battler) -> void:
	var foe := BattleRules.standing(_enemies)[0]
	await _attack(guest, foe, BattleGuest.choose_skill(guest, foe))


## Tura potwora: zwykły atak, zapowiedź mocnego ciosu, sam mocny cios albo stracona tura po przełamaniu.
func _enemy_turn(enemy: Battler) -> void:
	if enemy.charge:
		enemy.charge.closed = TeamRules.closed_moves(enemy, _party)
	var action := enemy.charge.next(_rng) if enemy.charge else Charge.Action.ATTACK
	_refresh()
	match action:
		Charge.Action.CHARGE:
			if _rage and _rage.gores_while_charging():
				await _attack(enemy, BattleRules.enemy_target(_party, _rng), null, false)
				if not enemy.is_charging() or BattleRules.outcome(_party, _enemies) != BattleRules.Outcome.ONGOING:
					return
			var move := enemy.charge.move
			if move.aims_at_one():
				BattleRules.aim(enemy, _party, _rng)
				_refresh()
			Sound.play(&"warning")
			await _hud.say(tr(move.announce) % enemy.display_name(), WARNING_TIME)
			if BattleRules.threatened(_party, _enemies).has(enemy.charge.target):
				await _hud.say(tr("BATTLE_AIMS_AT") % [enemy.display_name(), enemy.charge.target.display_name()], WARNING_TIME)
			if not _explained.has(enemy.charge.move):
				_explained.append(enemy.charge.move)
				await _hud.say(tr(enemy.charge.move.hint), HINT_TIME)
		Charge.Action.SKIP:
			await _hud.say(tr("BATTLE_RECOVERS") % enemy.display_name(), MESSAGE_TIME)
		Charge.Action.RELEASE when enemy.charge.move.is_support():
			await _rally(enemy)
		Charge.Action.RELEASE when enemy.charge.move.hits_all:
			await _blast(enemy)
		Charge.Action.RELEASE:
			var target := BattleRules.heavy_target(enemy, _party, _rng)
			await _attack(enemy, target, null, true)
			if enemy.charge.move.grip and RootGrip.can_seize(_party, target):
				await _seize(target, enemy.charge.move)
		_:
			await _attack(enemy, BattleRules.enemy_target(_party, _rng))


## Wsparcie stada (wycie wilka, soki korzonka): kto odzyskał HP, nad tym widać liczbę.
func _rally(caller: Battler) -> void:
	var healed := BattleRules.rally(caller, _enemies)
	Sound.play(&"heal" if caller.charge.move.rally_heal > 0.0 else &"warning")
	_refresh()
	for member: Battler in healed:
		if healed[member] > 0:
			_effects.number(_stage.actor(member), healed[member], BattleEffects.COLOR_HEAL)
	await _hud.say(tr(caller.charge.move.rally_text) % caller.display_name(), HINT_TIME)


## Cios we wszystkich stojących bohaterów naraz (EnemyMove.hits_all): bez doskoku, wybuch na każdym.
func _blast(enemy: Battler) -> void:
	_hud.say(tr("BATTLE_ATTACKS") % enemy.display_name())
	Sound.play(&"cast")
	await _stage.swing(enemy, Motion.CAST)
	var look := enemy.charge.move.look
	for target in BattleRules.standing(_party):
		var toward := (_stage.actor(target).feet() - _stage.actor(enemy).feet()).normalized()
		if look and look.effect:
			_effects.play_clip(_stage.actor(target), look.effect, toward)
		await _strike(target, BattleRules.heavy_strike(enemy, target, _rng), true, toward, &"spark")
	_hud.hide_message()


## Korzenie chwytają bohatera (RootGrip): od teraz są osobnym celem dla jego partnera.
func _seize(target: Battler, move: EnemyMove) -> void:
	_grip = RootGrip.new(target, move)
	_stage.relax(target)
	_stage.bind_with(_grip.roots, target)
	_hud.add_tag(_grip.roots, _stage, false)
	Sound.play(&"roots")
	_refresh()
	await _hud.say(tr("GUARD_SEIZED") % target.display_name(), WARNING_TIME)


## Tura oplątanego: szarpie się i nadrywa korzenie.
func _struggle() -> void:
	_grip.held.defending = false
	var torn := _grip.struggle(_rng)
	Sound.play(&"roots")
	_stage.flinch(_grip.held)
	_effects.number(_stage.actor(_grip.roots), torn, BattleEffects.COLOR_BLOCKED)
	_hud.flash_hp(_grip.roots)
	await _hud.say(tr("GUARD_STRUGGLES") % _grip.held.display_name(), MESSAGE_TIME)


## Korzenie puszczają: zerwane, zmęczone albo nie ma już komu pomóc.
func _loosen_roots(quietly := false) -> void:
	var grip := _grip
	_grip = null
	var node_left := grip.roots.is_alive()
	grip.let_go()
	if node_left and not quietly:
		await _knock_out(grip.roots)
	_hud.remove_tag(grip.roots)
	_stage.unbind(grip.roots)
	_refresh()
	if not quietly and grip.held.is_alive():
		await _hud.say(tr("GUARD_FREED") % grip.held.display_name(), MESSAGE_TIME)


## Tura bohatera: wybór w kwiecie (przy ciosie także celu) i jego wykonanie; zwraca, czy drużyna uciekła.
## Esc przy wyborze celu wraca do kwiatu na tę samą komendę.
func _hero_turn(member: Battler) -> bool:
	member.defending = false  # obrona trwa do następnej własnej tury
	_stage.relax(member)
	member.status.remove(StatusSet.Kind.COUNTER)  # kontra czeka tylko do następnej własnej tury
	var cursor_on := ""
	while true:
		var choice := await _choose_command(member, cursor_on)
		match choice[0]:
			FlowerMenu.CMD_EQUIP:
				await _hud.say(tr("BATTLE_EQUIPS") % member.display_name(), MESSAGE_TIME)
			FlowerMenu.CMD_DEFEND:
				member.defend()
				Sound.play(&"equip")
				_stage.play(member, Motion.GUARD)
				_refresh()
				await _hud.say(tr("BATTLE_DEFENDS") % member.display_name(), MESSAGE_TIME)
			FlowerMenu.CMD_FLEE:
				return await _try_flee()
			FlowerMenu.CMD_ITEMS:
				var item: Item = choice[1]
				if not item.is_throwable():
					await _use_item(member, item)
					return false
				var target := await _hud.pick_target(_enemies, {}, _loose_ends(null))
				if target == null:
					cursor_on = choice[0]
					continue
				await _throw_item(member, target, item)
			_:
				var skill: Skill = choice[1]
				if skill and not skill.is_attack() and skill.target != Skill.Target.ENEMY:
					await _use(member, skill, SkillAction.allies_of(member, skill, _party))
					return false
				var target := await _hud.pick_target(DuoStrike.targets(skill, _enemies), _hints(skill), _loose_ends(skill))
				if target == null:
					cursor_on = choice[0]
					continue
				if skill and skill.partner:
					await _strike_together(member, target, skill)
				elif skill and not skill.is_attack():
					await _use(member, skill, [target] as Array[Battler])
				else:
					await _attack(member, target, skill)
				if choice[0] == FlowerMenu.CMD_CRUX:
					member.crux.spend()  # po ciosie, żeby jego trafienie nie ładowało paska od razu
					_refresh()
		return false
	return false


## Cele poza potworami: korzenie trzymające partnera, w które wolno bić każdym zwykłym ciosem.
func _loose_ends(skill: Skill) -> Array[Battler]:
	var result: Array[Battler] = []
	if _grip and (skill == null or skill.is_attack() and skill.partner == null):
		result.append(_grip.roots)
	return result


## Wspólna technika (DuoStrike): zbliżenie na obu, igły i ogień lecą razem, a znak na celu wybucha.
func _strike_together(member: Battler, target: Battler, skill: Skill) -> void:
	var partner := DuoStrike.partner_of(skill, _party)
	var victim := _stage.actor(target)
	member.spend_sp(skill)
	Sound.play(&"power_up")
	await DuoCutIn.present(self, member, partner, tr(skill.display_name))
	var needles := partner.equipment.weapon.projectile if partner.equipment.weapon else null
	_stage.swing(partner, Motion.ATTACK)
	await _stage.swing(member, skill.look.motion)
	Sound.play(BattleSound.of_action(skill))
	if needles:
		_effects.launch(_stage.actor(partner), victim, needles)
	await _effects.launch(_stage.actor(member), victim, skill.look.projectile)
	var toward := (victim.feet() - _stage.actor(member).feet()).normalized()
	_effects.play_clip(victim, skill.look.effect, toward)
	var effect_end := get_tree().create_timer(skill.look.effect.length())
	var hit := DuoStrike.strike(member, target, skill, _party, _rng)
	_refresh()
	if hit.blocked:
		await _blocked(member, target, toward)
	else:
		bestiary.reveal(target.stats, hit.element)
		_effects.shake(DUO_SHAKE)
		await _strike(target, hit, true, toward, &"")
		if hit.interrupted:
			await _hud.say(tr("BATTLE_BREAK") % target.display_name(), MESSAGE_TIME)
	if effect_end.time_left > 0.0:
		await effect_end.timeout
	_hud.hide_message()


## Gracz wybiera działanie dla `member` w kwiecie (wybór startuje na komendzie `cursor_on`); zwraca
## [klucz komendy, umiejętność, przedmiot albo null]. Ekwipunek wraca tu tylko wtedy, gdy broń naprawdę
## zmieniono (inaczej kwiat otwiera się znowu).
func _choose_command(member: Battler, cursor_on := "") -> Array:
	while true:
		var choice := await _hud.choose(member, inventory, _can_flee, cursor_on)
		if choice[0] != FlowerMenu.CMD_EQUIP or await _change_equipment(member):
			_refresh()
			return choice
		cursor_on = FlowerMenu.CMD_EQUIP
	return []


## Ekran ekwipunku nad walką; zwraca, czy broń się zmieniła.
func _change_equipment(member: Battler) -> bool:
	var before := member.equipment.weapon
	var menu := EquipmentMenu.new()
	add_child(menu)
	menu.open(member, inventory)
	await menu.closed
	_stage.arm(member)
	return member.equipment.weapon != before


## Próba ucieczki: każda nieudana podnosi szansę następnej (FleeRule); nieudana zużywa turę.
func _try_flee() -> bool:
	Sound.play(&"dodge")
	if FleeRule.succeeds(_failed_flees, _rng.randf()):
		await _hud.say(tr("BATTLE_FLED"), MESSAGE_TIME)
		return true
	_failed_flees += 1
	await _hud.say(tr("BATTLE_FLEE_FAILED"), MESSAGE_TIME)
	return false


## Jak daleko od celu kończy się doskok (piksele); duży potwór (`width` kratek) staje dalej, żeby nikogo nie zasłonić.
static func dash_gap(toward: Vector2, width: int) -> float:
	return lerpf(DASH_GAP + (width - 1) * Grid.TILE_SIZE / 2.0, DASH_GAP_VERTICAL, absf(toward.y))


## Atak zwykły (`skill` = null) albo umiejętnością (płaci SP, mocniejszy cios): doskok, cios, powrót.
## `heavy`: zapowiedziany mocny cios potwora.
func _attack(attacker: Battler, target: Battler, skill: Skill = null, heavy := false) -> void:
	var victim := _stage.actor(target)
	var spot := _stage.actor(attacker).feet()
	var toward := (victim.feet() - spot).normalized()
	if skill:
		attacker.spend_sp(skill)
		_refresh()
		_hud.say(tr("BATTLE_USES_SKILL") % [attacker.display_name(), tr(skill.display_name)])
	else:
		_hud.say(tr("BATTLE_ATTACKS") % attacker.display_name())
	var look := _look_of(attacker, skill, heavy)
	if look == null or not look.stays_put():
		await _stage.run_to(attacker, victim.feet() - toward * dash_gap(toward, maxi(_stage.actor(attacker).width_cells(), victim.width_cells())), DASH_SPEED)
	var motion := look.motion if look else Motion.ATTACK
	Sound.play(BattleSound.of_action(skill))
	await _stage.swing(attacker, motion)
	if look and look.projectile:
		await _effects.launch(_stage.actor(attacker), victim, look.projectile)
	var effect_end: SceneTreeTimer = null
	if look and look.effect:
		_effects.play_clip(victim, look.effect, toward)
		effect_end = get_tree().create_timer(look.effect.length())
	var landed := false
	for i in (skill.hits if skill else 1):
		if not target.is_alive():
			break
		if i > 0:
			await _stage.swing(attacker, motion)
		var hit := BattleRules.heavy_strike(attacker, target, _rng) if heavy \
				else BattleRules.strike(attacker, target, skill, _rng)
		if skill and not hit.blocked and _party.has(attacker):
			bestiary.reveal(target.stats, hit.element)
		if hit.blocked:
			await _blocked(attacker, target, toward)
		elif hit.dodged:
			await _dodged(target)
		elif hit.missed:
			await _missed(attacker, target)
		else:
			landed = true
			await _strike(target, hit, skill != null or heavy, toward, _hit_kind(attacker, look))
			if hit.scorched > 0:
				_refresh()
				_effects.number(_stage.actor(attacker), hit.scorched, BattleEffects.COLOR_SKILL)
				await _hud.say(tr("BATTLE_SCORCHED") % attacker.display_name(), MESSAGE_TIME)
			if hit.poisoned:
				_refresh()
				await _hud.say(tr("BATTLE_POISONED") % target.display_name(), MESSAGE_TIME)
			if hit.drained > 0:
				_refresh()
				_effects.number(_stage.actor(attacker), hit.drained, BattleEffects.COLOR_HEAL)
				await _hud.say(tr("BATTLE_DRAINS") % [attacker.display_name(), hit.drained], MESSAGE_TIME)
			if hit.status_landed and target.is_alive():
				_refresh()
				await _hud.say(tr(STATUS_TEXT[skill.status]) % target.display_name(), MESSAGE_TIME)
			if hit.blinded:
				_refresh()
				await _hud.say(tr("BATTLE_BLINDED") % target.display_name(), MESSAGE_TIME)
			if hit.snared:
				await _hud.say(tr("BATTLE_ROOTED") % target.display_name(), MESSAGE_TIME)
			if hit.interrupted:
				_refresh()
				await _hud.say(tr("BATTLE_BREAK") % target.display_name(), MESSAGE_TIME)
			if hit.broke_stance:
				_refresh()
				await _hud.say(tr("BATTLE_BREAK") % attacker.display_name(), MESSAGE_TIME)
				await _learn_from_guard(target, attacker, attacker.stats.guard_break_dialogue)
		if not attacker.is_alive():
			break  # powaliła go tarcza z ognia
	if not attacker.is_alive():
		_hud.hide_message()
		await _knock_out(attacker)
		return
	await _stage.run_to(attacker, spot, DASH_SPEED)
	_stage.face_opponents(attacker)
	if effect_end and effect_end.time_left > 0.0:
		await effect_end.timeout  # efekt gaśnie, zanim trafiony się ruszy
	_hud.hide_message()
	if landed and target.is_alive() and target.status.has(StatusSet.Kind.COUNTER):
		target.status.remove(StatusSet.Kind.COUNTER)
		await _hud.say(tr("BATTLE_COUNTERS") % target.display_name(), MESSAGE_TIME)
		await _attack(target, attacker)


## Jak wygląda cios: umiejętność i mocny cios potwora mają swój wygląd, broń do rzucania sam pocisk; null = doskok i cios.
func _look_of(attacker: Battler, skill: Skill, heavy: bool) -> SkillLook:
	if skill:
		return skill.look
	if heavy:
		return attacker.charge.move.look
	var weapon := attacker.equipment.weapon
	return SkillLook.throwing(weapon.projectile) if weapon and weapon.projectile else attacker.stats.look


## Umiejętność bez ciosu (leczenie, wzmocnienie, klątwa, sadzonka): płaci SP, działa, mówi co zrobiła.
func _use(user: Battler, skill: Skill, targets: Array[Battler]) -> void:
	user.spend_sp(skill)
	_hud.say(tr("BATTLE_USES_SKILL") % [user.display_name(), tr(skill.display_name)])
	Sound.play(BattleSound.of_action(skill))
	await _show_skill(user, skill, targets)
	var was_charging := targets[0].is_charging()
	var wasted := SkillAction.is_wasted(skill, targets[0])
	var healed := SkillAction.apply(user, skill, targets)
	_refresh()
	await get_tree().create_timer(MESSAGE_TIME).timeout
	if skill.heal_ratio > 0.0:
		_effects.number(_stage.actor(targets[0]), healed, BattleEffects.COLOR_HEAL)
		await _hud.say(tr("BATTLE_HEALS") % [targets[0].display_name(), healed], MESSAGE_TIME)
	elif wasted:
		await _hud.say(tr("BATTLE_SNARE_WASTED") % targets[0].display_name(), MESSAGE_TIME)
	elif was_charging and targets[0].is_broken():
		await _hud.say(tr("BATTLE_BREAK") % targets[0].display_name(), MESSAGE_TIME)
		await _learn_from_guard(user, targets[0], targets[0].stats.guard_break_dialogue)
	elif skill.has_status:
		await _hud.say(tr(STATUS_TEXT[skill.status]) % targets[0].display_name(), MESSAGE_TIME)


## Ruch i efekt umiejętności bez ciosu: pocisk do pierwszego celu, efekt na każdym.
func _show_skill(user: Battler, skill: Skill, targets: Array[Battler]) -> void:
	var look := skill.look
	if look == null:
		return
	await _stage.swing(user, look.motion)
	if look.is_ranged():
		await _effects.launch(_stage.actor(user), _stage.actor(targets[0]), look.projectile)
	if look.effect:
		for target in targets:
			_effects.play_clip(_stage.actor(target), look.effect, _stage.forward(user), look.forward)


## Przedmiot z plecaka na sobie (mikstura): znika jedna sztuka, bohater odzyskuje HP.
func _use_item(user: Battler, item: Item) -> void:
	_hud.say(tr("BATTLE_USES_ITEM") % [user.display_name(), tr(item.display_name)])
	var healed := ItemUse.apply(item, user, inventory)
	_refresh()
	await get_tree().create_timer(MESSAGE_TIME).timeout
	Sound.play(&"heal")
	_effects.number(_stage.actor(user), healed, BattleEffects.COLOR_HEAL)
	await _hud.say(tr("BATTLE_HEALS") % [user.display_name(), healed], MESSAGE_TIME)


## Rzut przedmiotem (kamień) w wybranego potwora; pancerz go odbija (bez lekcji nowego ciosu).
func _throw_item(user: Battler, target: Battler, item: Item) -> void:
	_hud.say(tr("BATTLE_THROWS") % [user.display_name(), tr(item.display_name)])
	await get_tree().create_timer(MESSAGE_TIME).timeout
	Sound.play(&"swing")
	await _stage.swing(user, Motion.CAST)  # rzuca wolną ręką, nie zamachem broni
	var hit := ItemUse.throw_at(item, target, inventory, _rng)
	var victim := _stage.actor(target)
	var toward := (victim.feet() - _stage.actor(user).feet()).normalized()
	if item.icon:
		await _effects.launch(_stage.actor(user), victim, BattleClip.from_texture(item.icon))
	if hit.blocked:
		Sound.play(&"block")
		_effects.number(victim, 0, BattleEffects.COLOR_BLOCKED)
		await _effects.hit(victim, toward, &"spark", false)
		await _hud.say(tr("BATTLE_GUARD_BLOCK"), MESSAGE_TIME)
	else:
		await _strike(target, hit, false, toward, &"spark")
	_refresh()
	_hud.hide_message()


## Koniec tury: trucizna boli, sadzonka bije losowego wroga, potem czas efektów maleje.
func _end_turn(battler: Battler) -> void:
	var poisoned := BattleRules.poison_tick(battler)
	if poisoned > 0:
		Sound.play(&"curse")
		_effects.number(_stage.actor(battler), poisoned, BattleEffects.COLOR_BLOCKED)
		_refresh()
		await _hud.say(tr("BATTLE_POISON_HURTS") % [battler.display_name(), poisoned], MESSAGE_TIME)
	var burned := FireRules.burn_tick(battler)
	if burned > 0:
		Sound.play(&"fire")
		_effects.number(_stage.actor(battler), burned, BattleEffects.COLOR_SKILL)
		_refresh()
		await _hud.say(tr("BATTLE_BURN_HURTS") % battler.display_name(), MESSAGE_TIME)
		if not battler.is_alive():
			await _knock_out(battler)
	if _grip and _grip.held == battler and battler.is_alive():
		var squeezed := _grip.squeeze()
		if squeezed > 0:
			Sound.play(&"hit")
			_effects.number(_stage.actor(battler), squeezed, BattleEffects.COLOR_BLOCKED)
			_refresh()
			await _hud.say(tr("GUARD_SQUEEZED") % [battler.display_name(), squeezed], MESSAGE_TIME)
			if not battler.is_alive():
				await _knock_out(battler)
	if battler.is_alive() and battler.status.acts(StatusSet.Kind.SAPLING):
		var foes := BattleRules.standing(_enemies)
		if not foes.is_empty():
			var foe: Battler = foes[_rng.randi() % foes.size()]
			var damage := foe.take_damage(SkillAction.sapling_damage(battler, foe, _rng))
			Sound.play(&"roots")
			_effects.play_clip(_stage.actor(battler), SAPLING_LOOK.effect, _stage.forward(battler), SAPLING_LOOK.forward)
			_effects.number(_stage.actor(foe), damage, BattleEffects.COLOR_SKILL)
			if foe.is_alive():
				_stage.flinch(foe)
			await _hud.say(tr("BATTLE_SAPLING_HITS") % foe.display_name(), MESSAGE_TIME)
			if not foe.is_alive():
				await _knock_out(foe)
	battler.status.end_turn()


## Odkryte słabości i odporności stojących potworów na żywioł umiejętności `skill`
## (Battler -> Element.Affinity); zwykły atak (null) żywiołu nie ma.
func _hints(skill: Skill) -> Dictionary:
	var hints := {}
	for enemy in BattleRules.standing(_enemies):
		hints[enemy] = bestiary.hint(enemy.stats, skill.element) if skill else Element.Affinity.NORMAL
	return hints


## Cios trafił w `target` (`hit` z BattleRules.strike): liczba, błysk i odrzut, przy umiejętności (`strong`) wstrząs.
func _strike(target: Battler, hit: StrikeResult, strong: bool, toward: Vector2, kind: StringName) -> void:
	var victim := _stage.actor(target)
	Sound.play(BattleSound.of_strike(hit, kind))
	if hit.broke_guard:
		_hud.say(tr("BATTLE_GUARD_BROKEN") % target.display_name())
	elif hit.critical:
		_hud.say(tr("BATTLE_CRITICAL"))
	elif AFFINITY_TEXT.has(hit.affinity):
		_hud.say(tr(AFFINITY_TEXT[hit.affinity]) % target.display_name())
	if strong:
		_effects.shake(SKILL_SHAKE)
	_effects.number(victim, hit.damage, _damage_color(hit, strong))
	_hud.flash_hp(target)
	if target.is_alive():
		_stage.flinch(target)
	await _effects.hit(victim, toward, kind, strong, hit.element)
	_refresh()
	if not target.is_alive():
		await _knock_out(target)
	await get_tree().create_timer(AFTER_HIT).timeout


## Rysunek trafienia: ostrze tnie, gołe pięści, kamień i potwory krzeszą iskrę; efekt umiejętności go zastępuje.
func _hit_kind(attacker: Battler, look: SkillLook) -> StringName:
	if look and look.effect:
		return &""
	if _guests.has(attacker):
		return &"slash"
	var weapon := attacker.equipment.weapon if _party.has(attacker) else null
	return &"slash" if weapon and weapon.weapon_kind == Item.WeaponKind.BLADE else &"spark"


## Kolor liczby obrażeń: żywioł, umiejętność albo zwykły cios.
static func _damage_color(hit: StrikeResult, strong: bool) -> Color:
	return Element.COLORS.get(hit.element, BattleEffects.COLOR_SKILL if strong else UiStyle.COLOR_TEXT)


## Cel zrobił unik (Szczęście): 0 obrażeń i napis.
func _dodged(target: Battler) -> void:
	Sound.play(&"dodge")
	_effects.number(_stage.actor(target), 0, BattleEffects.COLOR_BLOCKED)
	await _hud.say(tr("BATTLE_DODGE") % target.display_name(), MESSAGE_TIME)


## Oślepiony nie trafił: 0 obrażeń i napis.
func _missed(attacker: Battler, target: Battler) -> void:
	Sound.play(&"dodge")
	_effects.number(_stage.actor(target), 0, BattleEffects.COLOR_BLOCKED)
	await _hud.say(tr("BATTLE_BLIND_MISS") % attacker.display_name(), MESSAGE_TIME)


## Cios odbił się od pancerza (0 obrażeń); może to być lekcja nowego ciosu.
func _blocked(attacker: Battler, target: Battler, toward: Vector2) -> void:
	Sound.play(&"block")
	_effects.number(_stage.actor(target), 0, BattleEffects.COLOR_BLOCKED)
	await _effects.hit(_stage.actor(target), toward, &"spark", false)
	await _hud.say(tr("BATTLE_GUARD_BLOCK"), MESSAGE_TIME)
	await _learn_from_guard(attacker, target, target.stats.guard_lesson_dialogue)


## Lekcja ciosu rozbijającego pancerz `enemy` (King Slime uczy cięcia), jeśli `hero` jej potrzebuje.
func _learn_from_guard(hero: Battler, enemy: Battler, dialogue: Dialogue) -> void:
	var lesson := BattleRules.guard_lesson(hero, enemy, _party)
	if lesson:
		await DialogueService.play(dialogue)
		hero.learn(lesson)
		await SkillReveal.present(self, lesson)


## Początek rundy: rozbite pancerze, którym minął czas, odrastają.
func _regrow_guards() -> void:
	for enemy in _enemies:
		if enemy.is_alive() and enemy.guard and enemy.guard.tick():
			_refresh()
			await _hud.say(tr("BATTLE_GUARD_RESTORED") % enemy.display_name(), MESSAGE_TIME)
	_refresh()


func _end(result: Result) -> void:
	_over = true
	if _grip:
		await _loosen_roots(true)
	if result != Result.FLED:
		Sound.play(&"victory" if result == Result.WON else &"defeat")
	_hud.hide_order()
	if result == Result.WON:
		_cheer()
	if result != Result.FLED:
		await _hud.say(tr(_end_message(result)), END_DELAY)
	if result == Result.LOST and spar == null:
		await _hud.say(tr("BATTLE_DEFEAT_PENALTY"), HINT_TIME)
		var lesson := BossLesson.xp_for(_enemies[0].stats, _party[0].level)
		if lesson > 0:
			await _hud.say(tr("GUARD_LESSON") % lesson, HINT_TIME)
	if result == Result.WON:
		await _give_rewards()
		await DialogueService.play(_victory_hint)
		if not _guests.is_empty():
			await DialogueService.play(_rage.rage.guest.farewell)
	if result != Result.LOST:
		BattleRules.raise_fallen(_party)
	if spar:
		spar.settle(_party)  # przed zejściem z areny: bohater wstaje i wraca na swoje miejsce
	BattleRules.restore_sp(_party)  # po nagrodach, żeby awans nie miał czego nadpisywać
	_hud.close()
	await _stage.leave()
	finished.emit(result)
	queue_free()


func _end_message(result: Result) -> String:
	if result == Result.WON:
		return "BATTLE_VICTORY"
	return "BATTLE_SPAR_LOST" if spar else "BATTLE_DEFEAT"


## Wygrana: stojący bohaterowie cieszą się, aż ruszą na swoje miejsca.
func _cheer() -> void:
	for member in BattleRules.standing(_party):
		_stage.play(member, Motion.VICTORY)


## Nagrody za wygraną (BattleRules): PD dla tych, którzy dotrwali, i złoto do portfela drużyny.
func _give_rewards() -> void:
	await _give_xp(BattleRules.xp_reward(_enemies))
	var gold := BattleRules.gold_reward(_enemies)
	if gold > 0:
		wallet.add(gold)
		Sound.play(&"coin")
		await _hud.say(tr("BATTLE_GOLD_GAINED") % gold, MESSAGE_TIME)


## PD i awanse z komunikatem.
func _give_xp(xp: int) -> void:
	if xp <= 0:
		return
	await _hud.say(tr("BATTLE_XP_GAINED") % xp, MESSAGE_TIME)
	for member in BattleRules.rewarded(_party):
		if member.gain_xp(xp) > 0:
			Sound.play(&"level_up")
			_refresh()
			await _hud.say(tr("BATTLE_LEVEL_UP") % [member.display_name(), member.level], MESSAGE_TIME)


# --- Efekty ---

func _knock_out(battler: Battler) -> void:
	_refresh()
	await _stage.fall(battler)
	if not _party.has(battler):
		if spar or (battler.stats.rage and battler.stats.rage.stays_down):
			return  # pokonany leży, nie znika
		await _effects.dissolve(_stage.actor(battler))  # potwór znika piksel po pikselu
		return
	var tween := create_tween()
	tween.tween_property(_stage.actor(battler).visual, "modulate", UiStyle.COLOR_DISABLED, 0.3)
	await tween.finished


# --- Budowa ---

func _build() -> void:
	_stage.cast(_party, _enemies)
	_effects = BattleEffects.new()
	_effects.fx_root = _stage.fx_root
	_effects.camera = _stage.camera
	add_child(_effects)
	_hud = BattleHud.new()
	_hud.name = "Hud"
	add_child(_hud)
	_hud.build(_party, _enemies, _stage)
	if _enemies[0].stats.rage:
		_rage = RageRule.new(_enemies[0])
		_stage.guest_slots = 1 if _rage.rage.guest else 0
	_hud.skill_hovered.connect(func(skill: Skill) -> void: _hud.show_hints(_hints(skill) if skill else {}))
	_hud.extra_check = func(skill: Skill) -> SkillCheck.Missing: return DuoStrike.missing(skill, _party, _enemies)
	_refresh()


## Odświeża karty i znaczniki (po zmianie HP, SP, obrony) i wygląd pancerzy na polu walki.
func _refresh() -> void:
	_hud.mark_threatened(BattleRules.threatened(_party, _enemies))
	_hud.refresh()
	_stage.show_guards()


func _show_turn(current: Battler) -> void:
	_hud.show_turn(TurnOrder.round(_side(), _enemies), _stage.heads(), current)
	_stage.show_guards()
