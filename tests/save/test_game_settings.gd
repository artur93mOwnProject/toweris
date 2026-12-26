extends TestCase

const LOADED: PackedStringArray = ["en", "pl"]


func _read(source: Dictionary) -> GameSettings:
	return GameSettings.from_dict(source, LOADED)


func test_settings_come_back() -> void:
	var settings := GameSettings.new()
	settings.locale = "pl"
	settings.random_battles = false
	settings.fullscreen = true
	settings.battle_speed = 3
	settings.travel_speed = 2
	settings.music_volume = 0
	settings.effects_volume = 10
	var source: Dictionary = JSON.parse_string(JSON.stringify(settings.to_dict()))
	assert_eq(_read(source).to_dict(), settings.to_dict())


func test_missing_and_wrong_values_fall_back_to_defaults() -> void:
	var defaults := GameSettings.new().to_dict()
	assert_eq(_read({}).to_dict(), defaults)
	assert_eq(_read({"locale": 5, "random_battles": "no", "fullscreen": 1, "battle_speed": [], "travel_speed": null, "music_volume": "loud"}).to_dict(), defaults)
	assert_eq(_read({"locale": "xx"}).locale, "")


func test_speed_stays_in_range() -> void:
	assert_eq(_read({"battle_speed": 50.0}).battle_speed, 3)
	assert_eq(_read({"travel_speed": -1.0}).travel_speed, 1)
	var rule := SpeedRule.new()
	rule.choose(SpeedRule.Context.BATTLE, 9)
	assert_eq(rule.speed(SpeedRule.Context.BATTLE), 3)


func test_volume_stays_in_range() -> void:
	assert_eq(_read({"music_volume": 50.0}).music_volume, Volume.MAX)
	assert_eq(_read({"effects_volume": -3.0}).effects_volume, 0)
