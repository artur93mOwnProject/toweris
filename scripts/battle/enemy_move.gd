class_name EnemyMove
extends Resource
## Mocny cios potwora (dane w data/moves/*.tres): potwór najpierw go zapowiada (traci turę na
## szykowanie), a w następnej turze uderza. Liczby to obrażenia przed Obroną celu.

@export var announce := ""  ## klucz tłumaczenia zapowiedzi, z %s na nazwę potwora
@export var damage_min := 1
@export var damage_max := 1
@export_range(0.0, 1.0) var chance := 0.35  ## szansa na zapowiedź w turze, w której potwór może ją zrobić
@export var hint := ""  ## klucz tłumaczenia: jak na ten cios odpowiedzieć (raz na walkę)
@export var breaks_on_brace := true  ## przyjęty w osłonie przełamuje potwora
@export var poison := 0  ## trucizna: HP co turę celu (osłona zmniejsza o połowę); 0 = bez trucizny
@export var poison_turns := 0
@export var drain := false  ## leczy potwora o zadane obrażenia; osłona to blokuje
@export var snare_turns := 0  ## tyle tur trafiony traci w korzeniach; osłona to blokuje
@export var rally := 0.0  ## zamiast ciosu wzmacnia wszystkie stojące potwory (0.4 = +40% obrażeń); 0 = zwykły cios
@export var rally_turns := 0
## Szykowanie przerywa jeden cios za co najmniej taką część max HP potwora (0 = nie przerywa).
@export_range(0.0, 1.0) var breaks_on_damage := 0.0
@export var pierces_brace := false  ## przebija osłonę: Obrona i Postawa obronna nic nie dają
@export var ignores_snare := false  ## sidła nie przerywają szykowania (łucznik stoi w miejscu, a ręce ma wolne)
@export var look: SkillLook  ## ruch, pocisk i efekt tego ciosu; null = zwykły doskok
@export var icon: Texture2D  ## ikona zamiaru nad szykującym się potworem; puste = zwykły mocny cios


## Czy Obrona jest najlepszą odpowiedzią: przełamuje albo zatrzymuje dodatkowy skutek, a cios bohatera nic by nie przerwał.
## Gdy szykowanie przerywa cios, Obrona zostaje wyjściem awaryjnym (mniej boli, ale wróg nie jest przełamany).
func is_answered_by_brace() -> bool:
	return not pierces_brace and (breaks_on_brace or breaks_on_damage <= 0.0 and (drain or snare_turns > 0))
