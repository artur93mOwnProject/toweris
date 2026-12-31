class_name SeedPod
extends Interactable
## Nasiono zwisające z korzenia nad sokiem: za wysoko i za daleko, ale igła Asebiego przetnie pęd. Spada wtedy
## na zawsze (`seed_flag`), a w świetle kwiatu wyrasta z niego most (SeedBridge). Celuje się z kratek `reach_cells`.
## Węzeł stoi na brzegu, przed którym zwisa korzeń; `Pod` to samo nasiono.

const FALL_TIME := 0.4

@export var seed_flag := ""
@export var landing := Vector2.ZERO  ## gdzie wpada (piksele względem węzła)

var _busy := false

@onready var _pod: Sprite2D = $Pod


func _ready() -> void:
	super()
	_pod.visible = not is_down()


func blocks(_c: Vector2i) -> bool:
	return false


func is_down() -> bool:
	return Game.has_flag(seed_flag)


func has_action(context: TalkContext) -> bool:
	return not is_down() and super(context)


func use() -> bool:
	if _busy or is_down():
		return true
	var partner := Partner.for_map(get_parent())
	if partner == null or not partner.is_with_hero():
		return false
	_knock_down(partner)
	return true


func _knock_down(partner: Partner) -> void:
	_busy = true
	await PartnerErrand.run(get_parent(), partner, func(errand: PartnerErrand) -> void:
		await errand.throw_at(position + _pod.position)
		Sound.play(&"hit")
		var fall := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		fall.tween_property(_pod, "position", landing, FALL_TIME).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		await fall.finished
		_pod.hide()
		Game.set_flag(seed_flag)
		await errand.wait(FALL_TIME))
	_busy = false
