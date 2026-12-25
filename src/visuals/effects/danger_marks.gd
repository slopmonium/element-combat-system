class_name DangerMarks
extends Node3D
## Warns of attacks that cover much ground, by drawing on it what they are about to strike:
## an enemy's breath or charge, where something thrown comes down, and whoever is about to blow up.

@export var battle: Battle


func _ready() -> void:
	battle.combatant_joined.connect(_on_joined)
	battle.lobbed.connect(_on_lobbed)
	battle.fuse_lit.connect(_on_fuse_lit)


func _on_joined(combatant: Combatant) -> void:
	var actor := combatant.body as Actor
	if actor and combatant.faction == Faction.Id.ENEMY:
		actor.abilities.started.connect(_warn_of)


func _warn_of(use: AbilityUse) -> void:
	for cue in use.ability.cues:
		var area := cue.danger(use.ability)
		if area:
			area.widen(use.user.growth)
			var mark := DangerMark.new(area, _time_to_leave(use.ability, cue), func() -> Transform3D: return _in_front_of(use))
			use.ended.connect(mark.call_off)
			use.user.body.tree_exiting.connect(mark.call_off)
			add_child(mark)


func _on_lobbed(lob: Lob) -> void:
	if lob.thrower.faction == Faction.Id.ENEMY:
		var landing := Transform3D(Basis(), lob.goal)
		_encircle([lob], lob.definition.blast, lob.definition.flight, func() -> Transform3D: return landing)


func _on_fuse_lit(fuse: Fuse) -> void:
	_encircle([fuse, fuse.carrier.body], fuse.definition.blast, fuse.definition.burning, func() -> Transform3D: return Transform3D(Basis(), fuse.carrier.position))


## The mark goes with whichever of [param causes] goes first.
func _encircle(causes: Array[Node], blast: BlastDefinition, delay: float, whence: Callable) -> void:
	var mark := DangerMark.new(DangerArea.fan(blast.reach(), 360.0), delay, whence)
	for cause in causes:
		cause.tree_exiting.connect(mark.call_off)
	add_child(mark)


## A mark lies where the attacker sets out from, so it is over once a leap begins.
static func _time_to_leave(ability: AbilityDefinition, cue: AbilityCue) -> float:
	return minf(cue.time, ability.lunge_start) if ability.lunge_distance > 0.0 else cue.time


static func _in_front_of(use: AbilityUse) -> Transform3D:
	return Transform3D(Basis.looking_at(use.aim), use.user.position)
