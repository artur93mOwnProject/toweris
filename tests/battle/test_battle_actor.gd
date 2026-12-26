extends TestCase
## Stopy postaci w walce: efekt zostaje na ziemi, nawet gdy potwór akurat podskakuje.

const SLIME: SpriteFrames = preload("res://data/sprites/slime_frames.tres")


func test_ground_ignores_the_hop() -> void:
	var spots := {}
	for frame in SLIME.get_frame_count(&"idle"):
		var node := Node2D.new()
		var sprite := AnimatedSprite2D.new()
		sprite.name = "Sprite"
		sprite.sprite_frames = SLIME
		sprite.animation = &"idle"
		sprite.frame = frame
		node.add_child(sprite)
		spots[BattleActor.new(node).ground()] = true
		node.free()
	assert_eq(spots.size(), 1, "to samo miejsce w każdej klatce podskoku")
