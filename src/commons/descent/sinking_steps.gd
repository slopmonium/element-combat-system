class_name SinkingSteps
extends Node3D
## The middle of the court's floor, cut into strips. They sink one below the other until they
## are steps. The pattern of the floor belongs to where it lies, so it stays whole.

const THICK := 1.3
const SECONDS := 4.5
## How much later the last strip begins to sink, as a share of all the time.
const LAG := 0.35

var _strips: Array[MeshInstance3D] = []
## What one stands on: a plate that tilts about its southern edge.
var _plate := AnimatableBody3D.new()


func _init(paving: Material) -> void:
	var box := BoxMesh.new()
	box.size = Vector3(CourtOpening.WIDE, THICK, CourtOpening.RUN)
	for index in CourtOpening.STEPS:
		var strip := MeshInstance3D.new()
		strip.mesh = box
		strip.material_override = paving
		_strips.append(strip)
		add_child(strip)
	_add_plate()
	sink(0.0)


## Becomes a staircase, at once or while everybody watches.
func open(at_once := false) -> void:
	if at_once:
		sink(1.0)
		return
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_method(sink, 0.0, 1.0, SECONDS)


## [param share] is how far it has come: 0 is level, 1 a staircase.
func sink(share: float) -> void:
	for index in _strips.size():
		var late := LAG * index / _strips.size()
		var down := smoothstep(0.0, 1.0, clampf((share - late) / (1.0 - LAG), 0.0, 1.0))
		_strips[index].position = Vector3(0, -THICK / 2.0 - down * (index + 1) * CourtOpening.DROP, CourtOpening.LONG / 2.0 - (index + 0.5) * CourtOpening.RUN)
	_plate.rotation.x = -atan(CourtOpening.DROP / CourtOpening.RUN) * smoothstep(0.0, 1.0, share)


func _add_plate() -> void:
	var shape := BoxShape3D.new()
	shape.size = Vector3(CourtOpening.WIDE, 0.6, CourtOpening.LONG * 1.09)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = Vector3(0, -0.3, -shape.size.z / 2.0)
	_plate.add_child(collider)
	_plate.sync_to_physics = false
	_plate.collision_layer = Stonework.LAYERS
	_plate.collision_mask = 0
	_plate.position.z = CourtOpening.LONG / 2.0
	add_child(_plate)
