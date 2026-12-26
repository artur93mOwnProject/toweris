extends TestCase
## Wygląd umiejętności: każda ma własny efekt, czary z żywiołem lecą z daleka, klipsy mają poprawne klatki.

const SKILLS := "res://data/skills/"


func test_every_skill_has_its_own_effect() -> void:
	var used := {}
	for skill in _skills():
		assert_true(skill.look != null and skill.look.effect != null, "%s ma efekt" % skill.display_name)
		assert_false(used.has(skill.look.effect), "%s: efekt nie powtarza się" % skill.display_name)
		used[skill.look.effect] = true


func test_spells_fly_and_blade_skills_need_a_dash() -> void:
	assert_true(_skill("ember_slash").look.is_ranged())
	assert_true(_skill("smoulder").look.is_ranged())
	assert_true(_skill("weaken").look.is_ranged())
	for blade: String in ["cleave", "twin_cut", "crux_strike"]:
		assert_false(_skill(blade).look.is_ranged(), blade)


func test_clip_strips_split_into_whole_frames() -> void:
	for skill in _skills():
		for clip: BattleClip in [skill.look.effect, skill.look.projectile]:
			if clip == null:
				continue
			assert_true(clip.front != null or clip.behind != null, "%s: klips ma obraz" % clip.resource_path)
			for strip: Texture2D in [clip.front, clip.behind]:
				if strip:
					assert_eq(strip.get_width() % clip.frames, 0, clip.resource_path)


func test_clip_time_and_frames() -> void:
	var clip := BattleClip.new()
	clip.frames = 4
	clip.fps = 8.0
	clip.loops = 2
	assert_eq(clip.length(), 1.0)
	assert_eq(clip.frame_at(0.0), 0)
	assert_eq(clip.frame_at(0.49), 3)
	assert_eq(clip.frame_at(0.5), 0, "druga pętla od początku")


func _skill(file: String) -> Skill:
	return load(SKILLS + file + ".tres")


func _skills() -> Array[Skill]:
	var result: Array[Skill] = []
	for file in ResourceLoader.list_directory(SKILLS):
		result.append(load(SKILLS + file))
	return result
