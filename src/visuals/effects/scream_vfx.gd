class_name ScreamVfx
extends Node
## Shows a scream that hurts: rings of sound run out over the ground, one after the other. It only listens.

const RINGS := 3
## Seconds between two of them.
const GAP := 0.11
## How much smaller each is than the one before, as a share.
const SHRINKING := 0.15
const SECONDS := 0.5
const THICKNESS := 0.2

@export var battle: Battle
@export var effects: EffectFactory


func _ready() -> void:
	battle.attack_swung.connect(_on_attack_swung)


func _on_attack_swung(attacker: Combatant, hit: HitDefinition, origin: Vector3, _forward: Vector3) -> void:
	if not hit.is_scream:
		return
	var color := EmblemCatalog.color_of(attacker.emblem)
	var rings := create_tween()
	for index in RINGS:
		rings.tween_callback(effects.ring.bind(origin, hit.reach * (1.0 - SHRINKING * index), color, SECONDS, THICKNESS))
		rings.tween_interval(GAP)
