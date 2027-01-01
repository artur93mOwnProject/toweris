class_name Battler
extends RefCounted
## Uczestnik walki w trakcie gry: statystyki, poziom, PD, aktualne HP i SP, znane umiejętności
## i założony ekwipunek (wszystko to zostaje drużynie między walkami).

var stats: BattlerStats
var level := 1
var xp := 0  # suma PD od początku gry
var hp: int
var sp: int
var skills := SkillLoadout.new()  ## poznane i przygotowane do walki
var equipment := Equipment.new()
var bloom_stage := 0  ## etap bloomu: 0 nasiono, 1 kiełek, 2 pąk, 3 rozkwit (otwiera pierścienie kwiatu)
var skill_points := 0  ## punkty rozwoju: 1 za każdy awans, wydawane na rangi umiejętności
var crux := CruxGauge.new()  ## pasek ciosu Crux (bohaterowie), pusty na starcie każdej walki
var guard: Guard  ## pancerz (tylko potwory z guard_regrow_turns > 0), inaczej null
var charge: Charge  ## szykowany mocny cios i przełamanie (tylko potwory z BattlerStats.heavy), inaczej null
var defending := false  ## obrona do następnej własnej tury: połowa obrażeń
var hp_floor := 0  ## ciosy nie zabiorą HP poniżej tej liczby (boss przed szałem, RageRule)
var status := StatusSet.new()  ## wzmocnienia i osłabienia, czyszczone na początku walki

const DEFEND_SP := 1  ## obrona odzyskuje tyle SP


func _init(s: BattlerStats) -> void:
	stats = s
	hp = max_hp()
	sp = max_sp()
	if stats.guard_regrow_turns > 0:
		guard = Guard.new(stats.guard_regrow_turns)
	if stats.heavy:
		charge = Charge.new(stats.heavy, stats.other_heavies)


## Nowy bohater na początku drogi: zna już to, z czym się urodził.
static func newcomer(s: BattlerStats) -> Battler:
	var hero := Battler.new(s)
	hero.learn_innate()
	return hero


## Uczy wrodzonych umiejętności, których postać jeszcze nie zna (nowa gra i zapis sprzed ich dodania).
func learn_innate() -> void:
	for skill in stats.innate_skills:
		learn(skill)


## Łączna liczba PD potrzebna do osiągnięcia poziomu: 2 → 10, 3 → 30, 4 → 60, 5 → 100…
static func xp_for_level(lvl: int) -> int:
	return 5 * (lvl - 1) * lvl


## Nazwa w bieżącym języku (display_name w .tres to klucz z locale/translations.csv).
func display_name() -> String:
	return TranslationServer.translate(stats.display_name)


func max_hp() -> int:
	return stats.max_hp + (level - 1) * stats.hp_per_level


func max_sp() -> int:
	return stats.max_sp + (level - 1) * stats.sp_per_level


## Atak: baza postaci, przyrost z poziomem i premia założonej broni.
func attack() -> int:
	return stats.attack + (level - 1) * stats.attack_per_level + equipment.attack_bonus()


## Obrażenia ciosu (min i max) = zakres postaci + Atak.
func damage_min() -> int:
	return stats.damage_min + attack()


func damage_max() -> int:
	return stats.damage_max + attack()


func defense() -> int:
	if stats.soft_when_broken and is_broken():
		return 0
	return _grown(stats.defense, stats.defense_per_level) + equipment.stat_bonus(&"defense_bonus")


func magic_defense() -> int:
	if stats.soft_when_broken and is_broken():
		return 0
	return _grown(stats.magic_defense, stats.magic_defense_per_level) + equipment.stat_bonus(&"magic_defense_bonus")


func power() -> int:
	return _grown(stats.power, stats.power_per_level) + equipment.stat_bonus(&"power_bonus")


func speed() -> int:
	return _grown(stats.speed, stats.speed_per_level) + equipment.stat_bonus(&"speed_bonus")


func luck() -> int:
	return _grown(stats.luck, stats.luck_per_level) + equipment.stat_bonus(&"luck_bonus")


## Statystyka po awansach: przyrost ułamkowy liczy się w dół (0.5 na poziom = +1 co dwa poziomy).
func _grown(base: int, per_level: float) -> int:
	return base + floori((level - 1) * per_level + 0.0001)


## Atak (min, max), gdyby postać miała założoną broń `weapon` zamiast obecnej (null = bez broni);
## podgląd w menu ekwipunku.
func damage_with(weapon: Item) -> Vector2i:
	var bonus := (weapon.attack_bonus if weapon else 0) - equipment.attack_bonus()
	return Vector2i(damage_min() + bonus, damage_max() + bonus)


## Czy postać umie używać tej rzeczy: broń musi być jej rodzaju, reszta pasuje każdemu.
func can_wear(item: Item) -> bool:
	return item.slot != Item.Slot.WEAPON or stats.weapon_kinds.is_empty() or stats.weapon_kinds.has(item.weapon_kind)


## Rzeczy z plecaka do wyboru w miejscu `slot` (Equipment.choices), tylko takie, których ta postać umie używać.
func gear_choices(slot: Item.Slot, inventory: Inventory) -> Array[Item]:
	return equipment.choices(slot, inventory, can_wear)


## Zapełnienie środka kwiatu w walce; postać bez ciosu Crux nie ma czego ładować.
func crux_fill() -> float:
	return crux.fill() if stats.crux_skill else 0.0


func xp_to_next_level() -> int:
	return xp_for_level(level + 1) - xp


func is_alive() -> bool:
	return hp > 0


func roll_attack(rng: RandomNumberGenerator) -> int:
	return rng.randi_range(damage_min(), damage_max())


## Obrażenia zwykłego ataku (`skill` = null) albo umiejętności (atak × moc umiejętności × Moc postaci).
func roll_damage(skill: Skill, rng: RandomNumberGenerator) -> int:
	var damage := roll_attack(rng)
	if skill == null:
		return damage
	return roundi(damage * skills.power_of(skill) * DamageRules.power_multiplier(power()))


func has_guard_up() -> bool:
	return guard != null and guard.is_up()


func is_charging() -> bool:
	return charge != null and charge.charging


func is_broken() -> bool:
	return charge != null and charge.broken


## Czy postać się osłania (Obrona albo Postawa obronna): tak przetrwany mocny cios przełamuje potwora.
func is_braced() -> bool:
	return defending or status.has(StatusSet.Kind.PROTECTED)


## Przełamanie potwora przez `by`: traci szykowany cios i turę, pancerz pęka, a `by` ładuje Crux.
func break_stance(by: Battler) -> void:
	by.crux.on_break()
	charge.shatter()
	if guard and guard.is_up():
		guard.shatter()


## Czy postać zna cios rozbijający pancerz.
func knows_guard_breaker() -> bool:
	return skills.known.any(func(skill: Skill) -> bool: return skill.breaks_guard)


## Czy postać może się nauczyć umiejętności: jeszcze jej nie zna, jej bloom ma ten żywioł i doszedł do etapu
## umiejętności.
func can_learn(skill: Skill) -> bool:
	return not skills.known.has(skill) and suits_bloom(skill) and skill.stage <= bloom_stage


## Czy umiejętność pasuje do bloomu: ogólna (bez żywiołu) do każdego, żywiołowa tylko do bloomu z tym żywiołem.
func suits_bloom(skill: Skill) -> bool:
	return skill.element == Element.Kind.NONE or stats.bloom_elements.has(skill.element)


## Uczy umiejętności (sama trafia w wolne miejsce kwiatu, jeśli jest); false, gdy się nie da.
func learn(skill: Skill) -> bool:
	if not can_learn(skill):
		return false
	skills.learn(skill, bloom_stage)
	return true


## Czego brakuje, żeby użyć umiejętności (NONE = można użyć).
func missing_for(skill: Skill) -> SkillCheck.Missing:
	var kind := equipment.weapon.weapon_kind if equipment.weapon else Item.WeaponKind.NONE
	return SkillCheck.missing(skill, sp, kind)


func can_use(skill: Skill) -> bool:
	return missing_for(skill) == SkillCheck.Missing.NONE


## Płaci SP za umiejętność (wcześniej sprawdź can_use).
func spend_sp(skill: Skill) -> void:
	sp = maxi(sp - skill.sp_cost, 0)


## Ile obrażeń naprawdę wejdzie z ciosu `amount` (w obronie połowa, zaokrąglona w górę).
func damage_taken(amount: int) -> int:
	return ceili(amount / 2.0) if defending else amount


## Przyjmuje cios `amount` (obrona go zmniejsza, chyba że cios ją przebija: `pierced`); zwraca, ile HP ubyło.
func take_damage(amount: int, pierced := false) -> int:
	var taken := amount if pierced else damage_taken(amount)
	hp = maxi(hp - taken, mini(hp_floor, hp))
	return taken


## Obrona do następnej własnej tury: połowa obrażeń i odrobina SP.
func defend() -> void:
	defending = true
	sp = mini(sp + DEFEND_SP, max_sp())


## Przywraca do `amount` HP (leżącego nie podnosi); zwraca, ile naprawdę przybyło.
func heal(amount: int) -> int:
	if not is_alive():
		return 0
	var before := hp
	hp = mini(hp + amount, max_hp())
	return hp - before


## Pełne HP i SP (awans, porażka, później odpoczynek).
func heal_full() -> void:
	hp = max_hp()
	sp = max_sp()


## Powalony wstaje po walce z odrobiną sił; stojącemu nic to nie daje.
func get_up() -> void:
	hp = maxi(hp, 1)


## Dodaje PD; zwraca, o ile poziomów bohater awansował. Awans leczy do pełna.
func gain_xp(amount: int) -> int:
	xp += amount
	var gained := 0
	while xp >= xp_for_level(level + 1):
		level += 1
		gained += 1
		skill_points += 1
	if gained > 0:
		heal_full()
	return gained
