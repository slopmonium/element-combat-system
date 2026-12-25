class_name Projectile
extends Node3D
## Moves a shot and lands it. Its looks are added by whoever listens to Battle.

signal expired(impact: bool)

var definition: ProjectileDefinition
var owner_combatant: Combatant

var _battle: Battle
var _target: Combatant
var _velocity: Vector3
var _left: float


func launch(
	battle: Battle, shooter: Combatant, shot: ProjectileDefinition, direction: Vector3, target: Combatant
) -> void:
	_battle = battle
	owner_combatant = shooter
	definition = shot
	_target = target
	_velocity = direction.normalized() * shot.speed
	_left = shot.lifetime


func _physics_process(delta: float) -> void:
	if not is_instance_valid(owner_combatant): # they were taken out of the world meanwhile
		_expire(false)
		return
	_steer(delta)
	global_position += _velocity * delta
	for foe in _battle.registry.hostile_to(owner_combatant, global_position, definition.size):
		if _battle.hits.land(owner_combatant, foe, definition.hit, global_position - _velocity * 0.1):
			_expire(true)
			return
	_left -= delta
	if _left <= 0.0:
		_expire(false)


func _steer(delta: float) -> void:
	if definition.homing <= 0.0 or not is_instance_valid(_target) or not _target.is_alive():
		return
	var wanted := (_target.position + Vector3.UP - global_position).normalized()
	var current := _velocity.normalized()
	var angle := current.angle_to(wanted)
	if angle > 0.001:
		var step := minf(deg_to_rad(definition.homing) * delta / angle, 1.0)
		_velocity = current.slerp(wanted, step) * definition.speed


## It struck something that is no fighter.
func stop() -> void:
	_expire(true)


func _expire(impact: bool) -> void:
	set_physics_process(false)
	expired.emit(impact)
	queue_free()
