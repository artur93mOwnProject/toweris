class_name SparkDuel
extends Node
## Prowadzi iskry w walce z bossem: pyta zasady (SparkField), pokazuje je na mapie (SparkView) i mówi, co się stało.
## Battle woła go tylko wtedy, gdy boss ma arenę (BattlerStats.arena).

const MESSAGE_TIME := 1.6
const SHAKE := 4
const RUN_SPEED := 420.0
const PLACE_TEXTS: Array[String] = ["SPARK_HERO", "SPARK_FOE", "SPARK_ROOT"]  ## kolejność jak SparkField.Place

var field: SparkField

var _hero: Battler
var _boss: Battler
var _hud: BattleHud
var _stage: BattleStage
var _effects: BattleEffects
var _view: SparkView
var _menu := SparkMenu.new()


func _init(hero: Battler, boss: Battler, hud: BattleHud, stage: BattleStage, effects: BattleEffects) -> void:
	_hero = hero
	_boss = boss
	_hud = hud
	_stage = stage
	_effects = effects
	field = SparkField.new(boss)


func _ready() -> void:
	_hud.add_child(_menu)


## Po wejściu na arenę: korzeń i iskry się pojawiają, bohater mówi, co z nimi zrobić.
func begin() -> void:
	_view = SparkView.new(field, _stage.actor(_hero), _stage.actor(_boss))
	_stage.fx_root.add_child(_view)
	_apply_bonus()
	await DialogueService.play(field.arena.intro)


func finish() -> void:
	_hero.spark_bonus = 0.0
	_view.hide()


## Gracz przekłada iskrę (bez utraty ruchu) albo rezygnuje.
func choose() -> void:
	var texts := PackedStringArray()
	var allowed: Array[bool] = []
	for place: SparkField.Place in SparkField.Place.values():
		var text := tr(PLACE_TEXTS[place])
		if place == SparkField.Place.ROOT and field.root_rest() > 0:
			text = tr("SPARK_ROOT_RESTS") % field.root_rest()
		elif field.count(place) > 0:
			text += " (%d)" % field.count(place)
		texts.append(text)
		allowed.append(field.can_move_to(place))
	_menu.open(texts, allowed)
	var index: int = await _menu.picked
	if index != SparkMenu.CANCELLED and field.move_to(index as SparkField.Place):
		Sound.play(&"fire")
		_apply_bonus()


## Po każdej turze: czy boss wpada w szał.
func check_rage() -> void:
	if not field.enrage(_boss):
		return
	_apply_bonus()
	Sound.play(&"warning")
	_effects.shake(SHAKE)
	await _hud.say(tr("BATTLE_RAGE") % _boss.display_name(), MESSAGE_TIME)


## Boss rusza z mocnym ciosem; true = korzeń go podciął i ciosu nie będzie.
func trips(boss: Battler) -> bool:
	if boss != _boss or not field.trip(_hero, boss):
		return false
	var actor := _stage.actor(boss)
	var home := actor.feet()
	await _stage.run_to(boss, _view.root_spot() + (home - _view.root_spot()).normalized() * Battle.DASH_GAP, RUN_SPEED)
	Sound.play(&"roots")
	_effects.shake(SHAKE)
	_stage.flinch(boss)
	await _view.lash()
	_apply_bonus()
	await _hud.say(tr("BATTLE_ROOT_TRIPS") % boss.display_name(), MESSAGE_TIME)
	await _stage.run_to(boss, home, BattleStage.RUN_SPEED)
	_stage.face_opponents(boss)
	return true


## Koniec tury bossa: iskry na nim parzą; zwraca zabrane HP.
func burns(boss: Battler) -> int:
	return field.burn(_hero, boss) if boss == _boss else 0


func _apply_bonus() -> void:
	_hero.spark_bonus = field.hero_bonus()
