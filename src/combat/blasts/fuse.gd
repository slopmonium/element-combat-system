class_name Fuse
extends Node3D
## Burns down on somebody who has fallen, and sets off what they carry. Its looks are added by
## whoever listens to Battle.

signal went_off

var definition: FuseDefinition
var carrier: Combatant

var _battle: Battle
var _left: float


func light(battle: Battle, by: Combatant, fuse: FuseDefinition) -> void:
	_battle = battle
	carrier = by
	definition = fuse
	_left = fuse.burning


func _physics_process(delta: float) -> void:
	if not is_instance_valid(carrier):
		queue_free()
		return
	global_position = carrier.position
	_left -= delta
	if _left <= 0.0:
		set_physics_process(false)
		went_off.emit()
		_battle.detonate(carrier, definition.blast, carrier.position)
		queue_free()
