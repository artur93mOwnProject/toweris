class_name RestOffer
extends Offer
## Nocleg w karczmie: pełne HP i SP całej drużyny (podnosi też leżących). Wypoczętym nie ma czego sprzedać.

const RESTED := "INN_RESTED"

var _party: Array[Battler]


func _init(cost: int, party: Array[Battler]) -> void:
	super(cost)
	_party = party


func title() -> String:
	return tr("INN_REST")


func info() -> String:
	var lines := PackedStringArray([tr("INN_REST_DESC")])
	for member in _party:
		lines.append(tr("INN_STATUS") % [member.display_name(), member.hp, member.max_hp(), member.sp, member.max_sp()])
	return "\n".join(lines)


func done_text() -> String:
	return tr("INN_SLEPT")


func _blocked() -> String:
	var tired := _party.any(func(m: Battler) -> bool: return m.hp < m.max_hp() or m.sp < m.max_sp())
	return "" if tired else RESTED


func _deliver() -> void:
	for member in _party:
		member.heal_full()


func sound() -> StringName:
	return &"sleep"
