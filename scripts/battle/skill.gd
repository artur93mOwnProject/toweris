class_name Skill
extends Resource
## Umiejętność w walce (dane w data/skills/*.tres): kosztuje SP, mnoży obrażenia zwykłego ataku
## i może wymagać założonej broni danego rodzaju (np. cięcie tylko bronią sieczną).

enum Target { ENEMY, SELF, PARTY, WOUNDED_ALLY }

@export var display_name := ""  ## klucz tłumaczenia, np. SKILL_CLEAVE
@export var icon: Texture2D  ## 16×16 na kafelku w kolorze płatka (tools/art/make_skill_icons.py)
@export var description := ""  ## klucz tłumaczenia opisu (widać go w menu walki)
@export var sp_cost := 0
@export var power := 1.0  ## mnożnik obrażeń zwykłego ataku
@export var required_weapon := Item.WeaponKind.NONE  ## NONE = bez wymagań
@export var breaks_guard := false  ## rozbija pancerz potwora (Guard)
@export var broken_bonus := 1.0  ## dodatkowy mnożnik na przełamanego wroga (ponad Charge.BROKEN_MULTIPLIER)
@export var element := Element.Kind.NONE  ## żywioł ciosu (słabości i odporności celu)
@export var petal := Petal.Kind.BLADE  ## płatek kwiatu, w którym jest w menu walki (FlowerMenu)
@export_range(0, 3) var stage := 0  ## etap bloomu potrzebny do nauki: 0 nasiono, 1 kiełek, 2 pąk, 3 rozkwit
@export_range(1, 3) var hits := 1  ## ile ciosów (Twin Cut = 2); moc dzieli się na ciosy

@export var sound := ""  ## efekt z assets/audio/effects/ na początku działania; pusty = zamach
@export var look: SkillLook  ## ruch, pocisk i efekt w walce; null = zwykły cios
@export_group("We dwóch")
@export var partner: BattlerStats  ## wspólna technika (DuoStrike): kto musi pomóc; null = zwykła umiejętność
@export var partner_sp := 0  ## tyle SP dokłada partner
@export_group("Działanie bez ciosu")  # efekt (status) może mieć też cios: nakłada go, gdy trafi
@export var target := Target.ENEMY
@export var heal_ratio := 0.0  ## leczy taką część max HP
@export var has_status := false
@export var status := StatusSet.Kind.POWER_UP
@export var status_turns := 0  ## ile tur właściciela trwa efekt
@export var status_value := 0.0  ## siła efektu (0.3 = 30%)


## Czy umiejętność jest ciosem (zadaje obrażenia od razu).
func is_attack() -> bool:
	return power > 0.0
