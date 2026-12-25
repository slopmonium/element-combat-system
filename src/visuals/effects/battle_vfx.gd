class_name BattleVfx
extends Node
## Draws what happens in a battle. It only listens and changes nothing.

const GOLD := Color("ffd76a")
const DANGER := Color("ff5a4a")
## How far above and below the chest blows are seen to land.
const SCATTER := 0.25
## Blows that reach further do so with a shockwave, not with the weapon.
const LONGEST_TRACE := 4.0
## A weapon that turns less than this much, in degrees, was hardly swung.
const FULL_SWING := 100.0
## The arc that a thrust is drawn for, if what it sets off hits all around.
const SLENDER := 60.0
## How large the warning over somebody of ordinary height is, and how far over the joint of their head.
const GLINT := 1.5
const OVER_HEAD := 0.45

@export var battle: Battle
@export var effects: EffectFactory


func _ready() -> void:
	battle.attack_swung.connect(_on_attack_swung)
	battle.dealer.dealt.connect(_on_dealt)
	battle.projectile_launched.connect(_on_projectile_launched)
	battle.field_placed.connect(_on_field_placed)
	battle.pack_called.connect(func(pack: HuntingPack) -> void: pack.add_child(PackLook.new(pack)))
	battle.onslaught_begun.connect(_on_onslaught_begun)
	battle.parried.connect(_on_parried)
	battle.rallied.connect(_on_rallied)
	battle.combatant_joined.connect(_on_joined)


func _on_joined(combatant: Combatant) -> void:
	var actor := combatant.body as Actor
	if actor == null:
		return
	if combatant.faction == Faction.Id.PLAYER:
		actor.abilities.started.connect(func(use: AbilityUse) -> void:
			if use.ability.energy_cost > 0.0 and not BurstCatalog.of(use.ability):
				_flourish(combatant))
		return
	actor.abilities.parry_window_opened.connect(func() -> void: _glint(actor, GOLD))
	actor.abilities.started.connect(func(use: AbilityUse) -> void:
		if not use.ability.can_be_parried() and use.has_target():
			_glint(actor, DANGER))


## Announces an ultimate that has no show of its own.
func _flourish(combatant: Combatant) -> void:
	var color := EmblemCatalog.color_of(combatant.emblem)
	# Over the head, so that it does not hide what the character does.
	effects.sigil(combatant.position + Vector3.UP * 2.75, combatant.emblem, 1.1, 0.7)
	effects.ring(combatant.position, 4.5, color, 0.7)
	effects.pillar(combatant.position, 0.9, color, Color.WHITE, 0.8)


func _glint(actor: Actor, color: Color) -> void:
	var size := clampf(actor.definition.height / 1.7, 0.6, 1.0)
	effects.star(ActorVisual.of(actor).joint(&"head").origin + Vector3.UP * OVER_HEAD * size, GLINT * size, color, 0.42)


func _on_attack_swung(attacker: Combatant, hit: HitDefinition, origin: Vector3, forward: Vector3) -> void:
	var color := EmblemCatalog.color_of(attacker.emblem) if hit.marks else EmblemCatalog.NEUTRAL
	color.a = 0.9 if attacker.faction == Faction.Id.PLAYER else 0.65
	var centre := origin + forward * hit.forward_offset
	var sweeps := _sweeps_of(attacker)
	if hit.arc >= 360.0:
		effects.ring(centre, hit.reach, color, 0.5, 0.34)
	elif sweeps.is_empty():
		sweeps = [Sweep.new(Vector3.UP, Vector3.FORWARD)]
	if hit.shakes_ground or hit.is_scream:
		return # what comes out of the ground or the mouth is seen instead
	var facing := Basis.looking_at(forward)
	for sweep in sweeps:
		_trace(attacker, origin, facing, sweep, hit, color)


## How the weapons travel right now. A staged ultimate may have better things to show.
static func _sweeps_of(attacker: Combatant) -> Array[Sweep]:
	var use := (attacker.body as Actor).abilities.current
	var burst := BurstCatalog.of(use.ability) if use else null
	var visual := ActorVisual.of(attacker.body)
	if visual == null or (burst and not burst.traces_weapon):
		return []
	return visual.sweeps()


## The path of the weapon. A level cut covers what the hit covers, which is measured on the
## ground. The more upright the cut is, the more it keeps to how far the weapon turns.
func _trace(attacker: Combatant, origin: Vector3, facing: Basis, sweep: Sweep, hit: HitDefinition, color: Color) -> void:
	var with_body := sweep.from != Vector3.ZERO
	var at := origin + (facing * sweep.from if with_body else attacker.heart - attacker.position)
	var reach := minf(hit.reach + minf(sweep.from.z, 0.0), LONGEST_TRACE) # as far as the blow, which is measured from the feet
	var all_around := hit.arc >= 360.0
	if sweep.is_thrust():
		effects.stab(at, facing * sweep.middle, reach, SLENDER if all_around else hit.arc, color, maxf(attacker.height / 1.7, 1.0) if with_body else 1.0)
		return
	if all_around and sweep.turn < FULL_SWING:
		return # a gesture that calls something down, not a swing
	var level := absf(sweep.axis.y)
	var middle := sweep.middle.lerp(Vector3.FORWARD, level)
	# A level cut dips ahead, which from behind would show only its edge.
	var axis := (sweep.axis * Vector3(1, 1, 1.0 - level)).normalized()
	effects.slash(at, facing * axis, facing * middle, reach, lerpf(sweep.turn, hit.arc, level), color)


func _on_dealt(report: HitReport) -> void:
	var color := EmblemCatalog.color_of(report.emblem)
	var size := 1.2 if report.heavy else 0.7
	if report.kind in [HitReport.Kind.BURN, HitReport.Kind.SHARED, HitReport.Kind.PACK]:
		size = 0.45
	var at := report.position + report.victim.heart - report.victim.position + Vector3(randf_range(-0.2, 0.2), randf_range(-SCATTER, SCATTER) * report.victim.height / 1.7, randf_range(-0.2, 0.2))
	effects.star(at, size, color.lightened(0.2), 0.22, randf() * PI)
	effects.shards(at, size * 1.5, color)


func _on_projectile_launched(projectile: Projectile) -> void:
	projectile.add_child(ProjectileLook.new(projectile.definition.size, EmblemCatalog.color_of(projectile.owner_combatant.emblem)))
	projectile.expired.connect(func(impact: bool) -> void:
		if impact:
			var color := EmblemCatalog.color_of(projectile.owner_combatant.emblem)
			effects.star(projectile.global_position, 1.1, color)
			effects.shards(projectile.global_position, 1.6, color))


func _on_field_placed(field: LingeringField) -> void:
	field.add_child(FieldLook.new(field))


func _on_onslaught_begun(onslaught: Onslaught) -> void:
	if onslaught.definition.kind == OnslaughtDefinition.Kind.TRAMPLE and onslaught.attacker.fallen_height > 0.0:
		effects.add_child(DiveLook.new(onslaught))
		return # it flies, so there is nothing to push off from
	effects.ring(onslaught.attacker.position, 3.2, EmblemCatalog.color_of(onslaught.attacker.emblem), 0.5)
	if onslaught.definition.kind == OnslaughtDefinition.Kind.BREATH:
		effects.add_child(BreathLook.new(onslaught))


func _on_parried(by: Combatant, attacker: Combatant) -> void:
	var middle := (by.position + attacker.position) / 2.0 + Vector3.UP * 1.1
	effects.star(middle, 2.1, GOLD, 0.4, PI / 4.0)
	effects.star(middle, 1.1, Color.WHITE, 0.3)
	effects.shards(middle, 3.4, GOLD, 0.6)
	effects.ring(middle, 4.0, GOLD, 0.5)


func _on_rallied(combatant: Combatant) -> void:
	var color := EmblemCatalog.color_of(combatant.emblem)
	effects.ring(combatant.position, 6.0, color, 0.9)
	effects.pillar(combatant.position, 0.7, color, color, 0.9)
