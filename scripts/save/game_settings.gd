class_name GameSettings
extends RefCounted
## Ustawienia gracza, osobno od zapisu gry (zostają też przy nowej grze): język, losowe walki, tempo, głośność, pełny ekran.
## Brakujące albo złe pola dostają wartości domyślne.

const FILE := "settings.json"

var locale := ""  ## pusty = język systemu
var random_battles := true
var fullscreen := false
var battle_speed := SpeedRule.NORMAL_SPEED
var travel_speed := SpeedRule.NORMAL_SPEED
var music_volume := Volume.DEFAULT
var effects_volume := Volume.DEFAULT


func to_dict() -> Dictionary:
	return {"locale": locale, "random_battles": random_battles, "fullscreen": fullscreen, "battle_speed": battle_speed, "travel_speed": travel_speed,
			"music_volume": music_volume, "effects_volume": effects_volume}


static func from_dict(source: Dictionary, locales: PackedStringArray) -> GameSettings:
	var settings := GameSettings.new()
	var saved_locale: Variant = source.get("locale")
	if saved_locale is String and locales.has(saved_locale):
		settings.locale = saved_locale
	var battles: Variant = source.get("random_battles")
	if battles is bool:
		settings.random_battles = battles
	var screen: Variant = source.get("fullscreen")
	if screen is bool:
		settings.fullscreen = screen
	settings.battle_speed = _speed(source.get("battle_speed"), SpeedRule.Context.BATTLE)
	settings.travel_speed = _speed(source.get("travel_speed"), SpeedRule.Context.TRAVEL)
	settings.music_volume = _volume(source.get("music_volume"))
	settings.effects_volume = _volume(source.get("effects_volume"))
	return settings


static func _volume(value: Variant) -> int:
	return int(clampf(value, 0, Volume.MAX)) if SaveFields.is_number(value) else Volume.DEFAULT


static func _speed(value: Variant, context: SpeedRule.Context) -> int:
	if not SaveFields.is_number(value):
		return SpeedRule.NORMAL_SPEED
	return int(clampf(value, SpeedRule.NORMAL_SPEED, SpeedRule.MAX_SPEED[context]))
