class_name BattleVfx
extends Node
## Draws what happens in a battle. It only listens and changes nothing.

const GOLD := Color("ffd76a")
const DANGER := Color("ff5a4a")

@export var battle: Battle
@export var effects: EffectFactory

var _reverse_next := false


func _ready() -> void:
	battle.attack_swung.connect(_on_attack_swung)
	battle.dealer.dealt.connect(_on_dealt)
	battle.projectile_launched.connect(_on_projectile_launched)
	battle.field_placed.connect(_on_field_placed)
	battle.parried.connect(_on_parried)
	battle.rallied.connect(_on_rallied)
	battle.combatant_joined.connect(_on_joined)


func _on_joined(combatant: Combatant) -> void:
	var actor := combatant.body as Actor
	if actor == null:
		return
	if combatant.faction == Faction.Id.PLAYER:
		actor.abilities.started.connect(func(use: AbilityUse) -> void:
			if use.ability.energy_cost > 0.0:
				_flourish(combatant))
		return
	actor.abilities.parry_window_opened.connect(func() -> void: _glint(actor, GOLD))
	actor.abilities.started.connect(func(use: AbilityUse) -> void:
		if not use.ability.can_be_parried() and use.has_target():
			_glint(actor, DANGER))


## Announces an ultimate.
func _flourish(combatant: Combatant) -> void:
	var color := EmblemCatalog.color_of(combatant.emblem)
	# Over the head, so that it does not hide what the character does.
	effects.sigil(combatant.position + Vector3.UP * 2.75, combatant.emblem, 1.1, 0.7)
	effects.ring(combatant.position, 4.5, color, 0.7)
	effects.pillar(combatant.position, 0.9, color, Color.WHITE, 0.8)


func _glint(actor: Actor, color: Color) -> void:
	var at := actor.global_position + Vector3.UP * (actor.definition.height + 0.25)
	effects.star(at, 1.5, color, 0.42)


func _on_attack_swung(attacker: Combatant, hit: HitDefinition, origin: Vector3, forward: Vector3) -> void:
	var color := EmblemCatalog.color_of(attacker.emblem) if hit.marks else EmblemCatalog.NEUTRAL
	color.a = 0.9 if attacker.faction == Faction.Id.PLAYER else 0.65
	var centre := origin + forward * hit.forward_offset
	if hit.arc >= 360.0:
		effects.ring(centre, hit.reach, color, 0.5, 0.34)
		return
	_reverse_next = not _reverse_next
	effects.slash(centre + Vector3.UP * 1.0, forward, hit.reach, hit.arc, color, randf_range(0.12, 0.5) * (1.0 if _reverse_next else -1.0), _reverse_next)


func _on_dealt(report: HitReport) -> void:
	var color := EmblemCatalog.color_of(report.emblem)
	var size := 1.2 if report.heavy else 0.7
	if report.kind in [HitReport.Kind.BURN, HitReport.Kind.SHARED]:
		size = 0.45
	var at := report.position + Vector3(randf_range(-0.2, 0.2), randf_range(0.8, 1.3), randf_range(-0.2, 0.2))
	effects.star(at, size, color.lightened(0.2), 0.22, randf() * PI)
	effects.shards(at, size * 1.5, color)


func _on_projectile_launched(projectile: Projectile) -> void:
	projectile.add_child(ProjectileLook.new(projectile))
	projectile.expired.connect(func(impact: bool) -> void:
		if impact:
			var color := EmblemCatalog.color_of(projectile.owner_combatant.emblem)
			effects.star(projectile.global_position, 1.1, color)
			effects.shards(projectile.global_position, 1.6, color))


func _on_field_placed(field: LingeringField) -> void:
	field.add_child(FieldLook.new(field))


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
