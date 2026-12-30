class_name Companion
extends Resource
## Ktoś, kto na stałe dołącza do drużyny (data/companions/*.tres): gracz nim steruje, zbiera PD i jest w zapisie gry.
## Dołącza, gdy ustawi się `join_flag`, np. przez TalkRule.sets_flag (PartyRoster). Sojusznik na jedną walkę to BattleGuest.

@export var stats: BattlerStats  ## potrzebuje BattlerStats.fighter, bo na mapie widać tylko pierwszego bohatera
@export var join_flag := ""
@export var gear: Array[Item] = []  ## przychodzi w tym, co ma na sobie


## Nowy członek drużyny z takim doświadczeniem jak `hero`, zdrowy i w swoim ekwipunku.
func recruit(hero: Battler) -> Battler:
	var member := Battler.newcomer(stats)
	var hands := Inventory.new()  # equip() bierze rzecz z plecaka
	for item in gear:
		hands.add(item)
		member.equipment.equip(item, hands)
	member.gain_xp(hero.xp)
	return member
