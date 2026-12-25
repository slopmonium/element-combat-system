class_name BlastVfx
extends Node
## Draws what is thrown, what is about to blow up, and what does. It only listens.

@export var battle: Battle
@export var effects: EffectFactory


func _ready() -> void:
	battle.lobbed.connect(_on_lobbed)
	battle.fuse_lit.connect(_on_fuse_lit)
	battle.detonated.connect(_on_detonated)


func _on_lobbed(lob: Lob) -> void:
	lob.add_child(LobLook.new(lob.definition.blast.style, EmblemCatalog.color_of(lob.thrower.emblem), lob.definition.flight))
	var visual := ActorVisual.of(lob.thrower.body)
	if visual:
		visual.let_go()


func _on_fuse_lit(fuse: Fuse) -> void:
	var visual := ActorVisual.of(fuse.carrier.body)
	if visual:
		fuse.add_child(FuseLook.new(visual, fuse.definition.burning, EmblemCatalog.color_of(fuse.carrier.emblem)))
		fuse.went_off.connect(visual.hide) # nothing is left of them


func _on_detonated(by: Combatant, blast: BlastDefinition, at: Vector3) -> void:
	var color := EmblemCatalog.color_of(by.emblem)
	effects.add_child(_burst(blast, at, color))
	effects.ring(at, blast.reach(), color, 0.45, 0.3)
	effects.star(at + Vector3.UP * 0.5, blast.reach() * 0.9, color.lightened(0.35), 0.2)
	effects.shards(at + Vector3.UP * 0.4, blast.reach() * 1.2, color, 0.5)


static func _burst(blast: BlastDefinition, at: Vector3, color: Color) -> Node3D:
	if blast.style == BlastDefinition.Style.CRYSTAL:
		return CrystalBurst.new(at, blast.reach(), color)
	return Fireball.new(at, blast.reach(), color)
