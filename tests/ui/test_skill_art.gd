extends TestCase
## Testy wyglądu umiejętności: każda ma własną ikonę 16×16, oferta nauki daje karcie to, czego trzeba, scena
## nauki powiększa ikonę o całe piksele, a płatek rysowany w kodzie trzyma się swoich wymiarów.

const SKILLS := "res://data/skills/"
const HERO_STATS := preload("res://data/battlers/hero.tres")
const TWIN_CUT := preload("res://data/skills/twin_cut.tres")


func test_every_skill_has_its_own_icon() -> void:
	var seen := {}
	for file in ResourceLoader.list_directory(SKILLS):
		var skill := load(SKILLS + file) as Skill
		assert_true(skill.icon != null, file)
		if skill.icon:
			assert_eq(skill.icon.get_size(), Vector2(16, 16), file)
			assert_false(seen.has(skill.icon.resource_path), file)
			seen[skill.icon.resource_path] = true


func test_lesson_card_shows_the_skill() -> void:
	var offer := LessonOffer.new(TWIN_CUT, 30, Battler.new(HERO_STATS))
	assert_eq(offer.icon(), TWIN_CUT.icon)
	assert_eq(offer.teaches(), TWIN_CUT)
	assert_eq(offer.tint(), Petal.COLORS[TWIN_CUT.petal])


func test_only_lessons_open_the_reveal() -> void:
	var potion := ItemOffer.new(load("res://data/items/potion.tres"), 8, Inventory.new())
	assert_eq(potion.teaches(), null)
	assert_eq(RespecOffer.new(10, Battler.new(HERO_STATS)).teaches(), null)


func test_reveal_icon_pops_above_its_size_and_settles() -> void:
	assert_eq(SkillReveal.icon_scale(0.0), 0)
	var biggest := 0
	for i in 100:
		biggest = maxi(biggest, SkillReveal.icon_scale(i / 100.0))
	assert_eq(biggest, SkillReveal.ICON_SCALE + 1)
	assert_eq(SkillReveal.icon_scale(SkillReveal.READY_AT), SkillReveal.ICON_SCALE)


func test_petal_stays_between_start_and_tip() -> void:
	var points := PetalShape.points(Vector2.ZERO, Vector2.UP, 10.0, 80.0, 25.0)
	assert_false(Geometry2D.triangulate_polygon(points).is_empty())
	for point in points:
		assert_true(point.y <= -9.0 and point.y >= -81.0 and absf(point.x) <= 26.0, str(point))
