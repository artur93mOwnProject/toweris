extends TestCase
## Testy wyglądu potworów: klatki animacji na mapie i w walce, lądowanie King Slime'a z zasadzki.

const SLIME := preload("res://scenes/monsters/slime.tscn")
const KING := preload("res://scenes/monsters/king_slime.tscn")
const MONSTER_STATS: Array[BattlerStats] = [
	preload("res://data/battlers/slime.tres"),
	preload("res://data/battlers/king_slime.tres"),
]


func _sprite_frames(scene: PackedScene) -> SpriteFrames:
	var monster := scene.instantiate()
	var sprite := monster.get_node("Sprite") as AnimatedSprite2D
	var frames := sprite.sprite_frames if sprite else null
	monster.free()
	return frames


func test_map_monsters_animate_idle_in_a_loop() -> void:
	for scene in [SLIME, KING]:
		var frames := _sprite_frames(scene)
		assert_true(frames != null, "%s: Sprite to AnimatedSprite2D z klatkami" % scene.resource_path)
		if frames:
			assert_true(frames.has_animation(MonsterLook.IDLE), "%s: animacja idle" % scene.resource_path)
			assert_true(frames.get_animation_loop(MonsterLook.IDLE), "%s: idle w pętli" % scene.resource_path)


func test_battle_uses_same_frames_as_map() -> void:
	assert_eq(MONSTER_STATS[0].battle_frames, _sprite_frames(SLIME), "slime")
	assert_eq(MONSTER_STATS[1].battle_frames, _sprite_frames(KING), "King Slime")


func test_all_frames_of_a_monster_have_one_size() -> void:
	for stats in MONSTER_STATS:
		var frames := stats.battle_frames
		var size := frames.get_frame_texture(MonsterLook.IDLE, 0).get_size()
		for anim in frames.get_animation_names():
			for i in frames.get_frame_count(anim):
				assert_eq(frames.get_frame_texture(anim, i).get_size(), size, "%s/%s/%d" % [stats.display_name, anim, i])


func test_king_lands_from_ambush_into_idle_pose() -> void:
	var frames := _sprite_frames(KING)
	assert_true(MonsterLook.can_land(frames), "King Slime ma lądowanie (bez pętli)")
	var last := frames.get_frame_count(MonsterLook.LAND) - 1
	assert_eq(frames.get_frame_texture(MonsterLook.LAND, last).resource_path,
		frames.get_frame_texture(MonsterLook.IDLE, 0).resource_path, "lądowanie kończy się postawą spoczynku")


func test_slime_has_no_landing() -> void:
	assert_false(MonsterLook.can_land(_sprite_frames(SLIME)))
	assert_false(MonsterLook.can_land(null))


func test_every_monster_has_battle_motions() -> void:
	for monster in ["bat", "beetle", "boar", "king_slime", "mushroom", "slime", "old_boar", "stump",
			"wolf"]:
		var frames: SpriteFrames = load("res://data/sprites/%s_frames.tres" % monster)
		for motion in [Motion.ATTACK, Motion.HURT, Motion.DEFEAT]:
			assert_true(Motion.exists(frames, motion), "%s: %s" % [monster, motion])


func test_motion_returns_to_idle_even_when_interrupted() -> void:
	var sprite := _sprite("slime")
	MonsterLook.play_motion(sprite, Motion.ATTACK)
	assert_true(MonsterLook.play_motion(sprite, Motion.HURT) > 0.0, "trafienie przerywa cios")
	assert_eq(sprite.animation, Motion.HURT)
	sprite.animation_finished.emit()
	assert_eq(sprite.animation, MonsterLook.IDLE, "po trafieniu wraca spoczynek")
	sprite.free()


func test_defeated_monster_stays_down() -> void:
	var sprite := _sprite("slime")
	MonsterLook.play_motion(sprite, Motion.HURT)
	MonsterLook.play_motion(sprite, Motion.DEFEAT)
	sprite.animation_finished.emit()
	assert_eq(sprite.animation, Motion.DEFEAT, "nie wstaje, choć trafienie miało wrócić do spoczynku")
	sprite.free()


func test_monster_without_motion_keeps_standing() -> void:
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = SpriteFrames.new()
	assert_eq(MonsterLook.play_motion(sprite, Motion.ATTACK), 0.0)
	sprite.free()


func _sprite(monster: String) -> AnimatedSprite2D:
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = load("res://data/sprites/%s_frames.tres" % monster)
	sprite.play(MonsterLook.IDLE)
	return sprite
