class_name ActorVisualDriver
extends Node
## Watches an actor and tells its visual what to show. Neither knows the other. Where the
## feet land is the one thing that goes the other way.
##
## The visual follows the actor from outside the physics step, so that hair and cloth see
## smooth movement at any frame rate.

const HIT_FLASH := Color(1.0, 1.0, 1.0, 0.75)
const LIGHT_BLOW := 0.7
const HEAVY_BLOW := 1.5

@export var actor: Actor
@export var fallback_visual: PackedScene

var visual: ActorVisual


func _ready() -> void:
	actor.prepared.connect(_on_prepared)


func _on_prepared() -> void:
	var scene := actor.definition.visual if actor.definition.visual else fallback_visual
	visual = scene.instantiate()
	visual.top_level = true
	visual.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	actor.add_child(visual)
	visual.global_transform = actor.global_transform
	visual.configure(actor.definition, EmblemCatalog.color_of(actor.combatant.emblem))
	if not actor.definition.throws_shadow:
		visual.throw_no_shadow()
	visual.stepped.connect(actor.stepped.emit)
	actor.abilities.started.connect(_on_ability_started)
	actor.abilities.finished.connect(func(_ability: AbilityDefinition) -> void: visual.stop_action())
	actor.abilities.interrupted.connect(func(_ability: AbilityDefinition) -> void: visual.stop_action())
	actor.climbed.connect(func(seconds: float) -> void: visual.play_action(&"climb", seconds, []))
	actor.motor.hauled.connect(func() -> void: visual.stop_action())
	actor.combatant.hit_taken.connect(_on_hit_taken)
	actor.fell.connect(_on_fell)
	actor.transformed.connect(func() -> void: visual.shed(EmblemCatalog.color_of(actor.combatant.emblem)))


func _process(_delta: float) -> void:
	if visual == null:
		return
	visual.global_transform = actor.get_global_transform_interpolated()
	if not actor.combatant.on_field:
		return
	visual.grow(actor.combatant.growth)
	visual.set_action_speed(actor.combatant.stats.value(Stat.Id.ATTACK_SPEED))
	visual.set_motion(
		actor.motor.walk_speed() / actor.definition.move_speed, not actor.motor.is_grounded()
	)
	visual.set_course(actor.motor.course())
	visual.set_panicking(actor.panicking)
	visual.set_helpless(actor.is_helpless() and actor.combatant.is_alive())
	visual.set_asleep(actor.combatant.asleep)


func _on_ability_started(use: AbilityUse) -> void:
	var ability := use.ability
	var cues: PackedFloat32Array = []
	for cue in ability.cues:
		if not cues.has(cue.time):
			cues.append(cue.time)
	cues.sort()
	visual.play_action(ability.animation, ability.duration, cues)


## Nothing is left of whoever was hollow.
func _on_fell() -> void:
	if actor.combatant.hollow:
		visual.hide()
	else:
		visual.play_defeat()


func _on_hit_taken(report: HitReport) -> void:
	visual.flash(HIT_FLASH, 0.09)
	if report.kind == HitReport.Kind.BURN:
		return
	var away := Vector3.ZERO
	if report.attacker and report.attacker != report.victim:
		away = (report.victim.position - report.attacker.position) * Vector3(1, 0, 1)
	if away.is_zero_approx():
		away = actor.global_basis.z
	visual.recoil(away.normalized() * (HEAVY_BLOW if report.heavy else LIGHT_BLOW))
