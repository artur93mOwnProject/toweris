class_name Skill
extends Resource
## Umiejętność w walce (dane w data/skills/*.tres): kosztuje SP, mnoży obrażenia zwykłego ataku
## i może wymagać założonej broni danego rodzaju (np. cięcie tylko bronią sieczną).

@export var display_name := ""  ## klucz tłumaczenia, np. SKILL_CLEAVE
@export var description := ""  ## klucz tłumaczenia opisu (widać go w menu walki)
@export var sp_cost := 0
@export var power := 1.0  ## mnożnik obrażeń zwykłego ataku
@export var required_weapon := Item.WeaponKind.NONE  ## NONE = bez wymagań
@export var breaks_guard := false  ## rozbija pancerz potwora (Guard)
@export var element := Element.Kind.NONE  ## żywioł ciosu (słabości i odporności celu)
@export var petal := Petal.Kind.BLADE  ## płatek kwiatu, w którym jest w menu walki (FlowerMenu)
@export_range(0, 3) var stage := 0  ## etap bloomu potrzebny do nauki: 0 nasiono, 1 kiełek, 2 pąk, 3 rozkwit
