extends TestCase
## Który znak w dymku pasuje do rozmowy (MarkerLook) i czy nowina zawsze znika po przeczytaniu.


func _rule(marker: TalkRule.Marker, changes := {}) -> TalkRule:
	var rule := TalkRule.new()
	rule.marker = marker
	for key: String in changes:
		rule.set(key, changes[key])
	return rule


func test_every_situation_has_its_own_sign() -> void:
	assert_eq(MarkerLook.of(null), MarkerLook.Kind.NONE)
	assert_eq(MarkerLook.of(_rule(TalkRule.Marker.NONE)), MarkerLook.Kind.NONE)
	assert_eq(MarkerLook.of(_rule(TalkRule.Marker.PICKUP)), MarkerLook.Kind.NONE, "przedmiot ma tylko błysk")
	assert_eq(MarkerLook.of(_rule(TalkRule.Marker.QUEST)), MarkerLook.Kind.MAIN)
	assert_eq(MarkerLook.of(_rule(TalkRule.Marker.QUEST, {side = true})), MarkerLook.Kind.SIDE)
	assert_eq(MarkerLook.of(_rule(TalkRule.Marker.TURN_IN, {side = true})), MarkerLook.Kind.TURN_IN)
	assert_eq(MarkerLook.of(_rule(TalkRule.Marker.TURN_IN, {step = true})), MarkerLook.Kind.MAIN)
	assert_eq(MarkerLook.of(_rule(TalkRule.Marker.QUEST, {duel = PackedScene.new()})), MarkerLook.Kind.FIGHT)
	assert_eq(MarkerLook.of(_rule(TalkRule.Marker.NONE, {rests = true})), MarkerLook.Kind.REST)
	assert_eq(MarkerLook.of(_rule(TalkRule.Marker.NONE, {news = true})), MarkerLook.Kind.NEWS)


func test_news_disappear_after_reading() -> void:
	for file in DirAccess.get_files_at("res://data/talks"):
		if not file.ends_with(".tres"):
			continue
		for rule in (load("res://data/talks/" + file) as Talk).rules:
			if rule.news:
				assert_true(rule.missing_flags.has(rule.sets_flag), file + ": nowina musi zniknąć po rozmowie")
