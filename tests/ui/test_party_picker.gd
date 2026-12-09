extends TestCase
## Testy wyboru postaci w menu (PartyPicker): przełączanie z zawijaniem, jedna postać, pusta drużyna.


func _party(size: int) -> Array[Battler]:
	var members: Array[Battler] = []
	for i in size:
		members.append(Battler.new(BattlerStats.new()))
	return members


func test_switches_and_wraps() -> void:
	var party := _party(3)
	var picker := PartyPicker.new(party)
	assert_true(picker.can_switch())
	assert_true(picker.step(1))
	assert_eq(picker.current(), party[1])
	picker.step(-2)
	assert_eq(picker.current(), party[2])
	picker.step(1)
	assert_eq(picker.current(), party[0])


func test_single_member_cannot_switch() -> void:
	var party := _party(1)
	var picker := PartyPicker.new(party)
	assert_false(picker.can_switch())
	assert_false(picker.step(1))
	assert_eq(picker.current(), party[0])


func test_start_index_is_clamped() -> void:
	var party := _party(2)
	assert_eq(PartyPicker.new(party, 5).index(), 1)


func test_empty_party_has_no_current() -> void:
	var picker := PartyPicker.new(_party(0))
	assert_eq(picker.current(), null)
	assert_false(picker.step(1))
