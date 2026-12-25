class_name SparkVfx
extends Node3D
## What a fight throws off: sparks, embers, dust, and light on everything around it. It
## comes on top of BattleVfx, and weaker machines do without.

const GOLD := Color("ffc24a")
const LIGHT_LIMIT := 8

@export var battle: Battle

var detail := GraphicsQuality.Effects.SIMPLE

var _lights := Node3D.new()


func _ready() -> void:
	add_child(_lights)
	battle.dealer.dealt.connect(_on_dealt)
	battle.attack_swung.connect(_on_attack_swung)
	battle.parried.connect(_on_parried)
	battle.rallied.connect(func(combatant: Combatant) -> void: _erupt(combatant.position, EmblemCatalog.color_of(combatant.emblem), 0.8))
	battle.reactions.reacted.connect(_on_reacted)
	battle.projectile_launched.connect(_on_projectile_launched)
	battle.onslaught_begun.connect(_on_onslaught_begun)
	battle.detonated.connect(_on_detonated)
	battle.combatant_joined.connect(_on_joined)


func _on_joined(combatant: Combatant) -> void:
	var actor := combatant.body as Actor
	if actor == null:
		return
	actor.jumped.connect(func() -> void: _kick_up_dust(actor.global_position, 5, 1.6))
	actor.abilities.started.connect(func(use: AbilityUse) -> void:
		if use.ability.id == &"dodge":
			_kick_up_dust(actor.global_position, 9, 3.0)
		elif use.ability.energy_cost > 0.0 and not BurstCatalog.of(use.ability):
			_erupt(actor.global_position, EmblemCatalog.color_of(combatant.emblem), 1.5))


func _on_dealt(report: HitReport) -> void:
	if report.kind in [HitReport.Kind.BURN, HitReport.Kind.SHARED]:
		return
	var color := EmblemCatalog.color_of(report.emblem)
	var chest := report.position + report.victim.heart - report.victim.position
	var away := (report.position - report.attacker.position).normalized() if report.attacker else Vector3.UP
	_throw(ParticleBurst.sparks(color, _count(_sparks_of(report)), 9.0 if report.heavy else 6.0, (away + Vector3.UP * 0.8).normalized()), chest)
	if report.kind != HitReport.Kind.PACK:
		_shine(chest, color, 3.5 if report.heavy else 1.6, 5.0 if report.heavy else 3.5, 0.3)


static func _sparks_of(report: HitReport) -> int:
	if report.kind == HitReport.Kind.PACK:
		return 5
	return 22 if report.heavy else 10


func _on_attack_swung(_attacker: Combatant, hit: HitDefinition, origin: Vector3, forward: Vector3) -> void:
	if hit.arc >= 360.0:
		_kick_up_dust(origin + forward * hit.forward_offset, 12, hit.reach * 2.4)


func _on_parried(by: Combatant, attacker: Combatant) -> void:
	var middle := (by.position + attacker.position) / 2.0 + Vector3.UP * 1.1
	_throw(ParticleBurst.sparks(GOLD, _count(46), 12.0), middle)
	_shine(middle, GOLD, 7.0, 9.0, 0.5)


func _on_reacted(report: ReactionReport) -> void:
	var first := EmblemCatalog.color_of(report.earlier)
	var second := EmblemCatalog.color_of(report.trigger)
	_throw(ParticleBurst.embers(first, _count(24), 1.2), report.position)
	_throw(ParticleBurst.embers(second, _count(24), 0.8), report.position)
	_shine(report.position + Vector3.UP * 1.6, second, 5.0, 8.0, 0.7)
	if report.definition.family() == ReactionDefinition.Family.SCHISM:
		_throw(ParticleBurst.sparks(first, _count(40), 13.0), report.position + Vector3.UP)
		_kick_up_dust(report.position, 22, 7.0)


## The light travels with the shot.
func _on_projectile_launched(projectile: Projectile) -> void:
	if detail < GraphicsQuality.Effects.CINEMATIC:
		return
	var lamp := OmniLight3D.new()
	lamp.light_color = EmblemCatalog.color_of(projectile.owner_combatant.emblem)
	lamp.light_energy = 2.4
	lamp.omni_range = 4.5
	lamp.light_volumetric_fog_energy = 2.0
	projectile.add_child(lamp)


func _on_onslaught_begun(onslaught: Onslaught) -> void:
	if detail == GraphicsQuality.Effects.SIMPLE:
		return
	var color := EmblemCatalog.color_of(onslaught.attacker.emblem)
	var sparks := OnslaughtSparks.new(onslaught)
	sparks.dust_wanted.connect(func(at: Vector3) -> void: _kick_up_dust(at, 6, 3.4))
	sparks.embers_wanted.connect(func(at: Vector3) -> void: _throw(ParticleBurst.embers(color, _count(9), 1.1, 0.9), at))
	onslaught.add_child(sparks)


func _on_detonated(by: Combatant, blast: BlastDefinition, at: Vector3) -> void:
	var color := EmblemCatalog.color_of(by.emblem)
	_throw(ParticleBurst.sparks(color, _count(roundi(12 * blast.reach())), 4.0 * blast.reach()), at + Vector3.UP * 0.4)
	_kick_up_dust(at, roundi(6 * blast.reach()), 2.6 * blast.reach())
	_shine(at + Vector3.UP, color, 2.6 * blast.reach(), 3.0 * blast.reach(), 0.45)


func _erupt(at: Vector3, color: Color, strength: float) -> void:
	_throw(ParticleBurst.embers(color, _count(roundi(40 * strength)), 1.6 * strength, 1.8), at)
	_shine(at + Vector3.UP * 1.5, color, 6.0 * strength, 7.0 * strength, 0.9)


func _kick_up_dust(at: Vector3, count: int, speed: float) -> void:
	_throw(ParticleBurst.dust(_count(count), speed), Vector3(at.x, at.y + 0.18, at.z))


func _count(basis: int) -> int:
	return basis * 2 if detail == GraphicsQuality.Effects.CINEMATIC else basis


func _throw(burst: ParticleBurst, at: Vector3) -> void:
	if detail == GraphicsQuality.Effects.SIMPLE:
		burst.free()
		return
	add_child(burst)
	burst.global_position = at
	burst.emitting = true


func _shine(at: Vector3, color: Color, energy: float, reach: float, seconds: float) -> void:
	if detail < GraphicsQuality.Effects.CINEMATIC or _lights.get_child_count() >= LIGHT_LIMIT:
		return
	var light := FlashLight.new(color, energy, reach, seconds)
	_lights.add_child(light)
	light.global_position = at
