extends TestCase
## Ruchy bohatera w walce: komplet kierunków, czas ciosu i wybór ruchu do umiejętności.

const FRAMES := preload("res://data/sprites/hero_battle_frames.tres")


func test_hero_has_every_motion_for_every_side_of_the_arena() -> void:
	for motion: StringName in [Motion.ATTACK, Motion.HURT, Motion.CAST, Motion.GUARD, Motion.DEFEAT]:
		for direction: String in ["east", "west", "north"]:
			assert_eq(Motion.directed(FRAMES, motion, direction), StringName("%s_%s" % [motion, direction]))


func test_missing_direction_falls_back_to_front() -> void:
	assert_eq(Motion.directed(FRAMES, Motion.VICTORY, "west"), &"victory_south")
	assert_eq(Motion.directed(FRAMES, &"dance", "west"), &"", "nieznany ruch: postać stoi")
	assert_eq(Motion.directed(null, Motion.ATTACK, "west"), &"")


func test_motion_length_comes_from_frames() -> void:
	assert_true(is_equal_approx(Motion.length(FRAMES, &"attack_west"), 8.0 / 14.0))
	assert_eq(Motion.length(FRAMES, &"dance"), 0.0)


func test_weapon_motion_wins_over_bare_hands() -> void:
	var axe: Item = load("res://data/items/axe.tres")
	var with_axe: Array[SpriteFrames] = [axe.battle_frames, FRAMES]
	var bare: Array[SpriteFrames] = [null, FRAMES]
	for direction: String in ["east", "west", "north"]:
		assert_eq(Motion.find(with_axe, Motion.ATTACK, direction)[0], axe.battle_frames, "siekiera w ręku")
		assert_eq(Motion.find(with_axe, Motion.HEAVY, direction)[0], axe.battle_frames)
		assert_eq(Motion.find(with_axe, Motion.CAST, direction)[0], FRAMES, "czar rzuca wolną ręką")
		assert_eq(Motion.find(bare, Motion.HEAVY, direction)[1], StringName("attack_" + direction), "bez broni zwykły cios")
	assert_eq(Motion.find(bare, &"dance", "east"), [])
