class_name Crevice
extends Interactable
## Szczelina w ścianie z żywego drewna: przeciśnie się nią tylko drobny towarzysz. Za nią, w niszy, jest dźwignia
## (`lever_name`), którą on przestawia i wraca. Gdy towarzysza nie ma obok, zostaje zwykła rozmowa (`talk`).
## Węzeł stoi na kratce ściany nad podłogą.

@export var lever_name := ""
@export var landing := Vector2i.ZERO  ## kratka mapy po drugiej stronie

var _busy := false


func has_action(context: TalkContext) -> bool:
	return not _is_spent() and super(context)


func use() -> bool:
	if _busy or _is_spent():
		return true
	var partner := Partner.for_map(get_parent())
	if partner == null or not partner.is_with_hero():
		return false
	_send(partner)
	return true


## Dźwignia jednorazowa już pociągnięta: nie ma po co tam wracać.
func _is_spent() -> bool:
	var lever := _lever()
	return lever is OneWaySwitch and lever.is_switched()


func _lever() -> SwitchObject:
	return get_parent().get_node(lever_name) as SwitchObject


func _send(partner: Partner) -> void:
	_busy = true
	await PartnerErrand.run(get_parent(), partner, func(errand: PartnerErrand) -> void:
		await errand.pull_through(cell, landing, _lever()))
	_busy = false
