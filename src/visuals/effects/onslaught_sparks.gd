class_name OnslaughtSparks
extends Node
## Asks for loose matter again and again while an onslaught goes on: dust from under a charge,
## embers from along a breath. SparkVfx throws it.

signal dust_wanted(at: Vector3)
signal embers_wanted(at: Vector3)

const EVERY := {OnslaughtDefinition.Kind.TRAMPLE: 0.09, OnslaughtDefinition.Kind.BREATH: 0.16}

var _onslaught: Onslaught
var _until := 0.0


func _init(onslaught: Onslaught) -> void:
	_onslaught = onslaught


func _process(delta: float) -> void:
	_until -= delta
	if _until > 0.0:
		return
	_until = EVERY[_onslaught.definition.kind]
	if _onslaught.definition.kind == OnslaughtDefinition.Kind.TRAMPLE:
		dust_wanted.emit(_onslaught.global_position)
	else:
		embers_wanted.emit(_onslaught.global_position + _onslaught.forward() * _onslaught.definition.hit.reach * randf_range(0.45, 0.9))
