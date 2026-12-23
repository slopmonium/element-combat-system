class_name SwaySimulator
extends SpringBoneSimulator3D
## Swings sheets of cloth or hair on the skeleton it is added to. The engine simulates the
## joints. This sets it up for a [SwayFabric] and makes it behave the same at any frame rate.

## The engine applies its settings once per frame. They are meant for this many a second.
const TUNED_FOR := 60.0
const LONGEST_FRAME := 1.0 / 24.0
## Tuning is slow, so it follows the usual frame time and lets small changes pass.
const SMOOTHING := 0.08
const TOLERANCE := 0.2

var _tuning: Array[SwayFabric] = [] # for each chain
var _usual_pace := 1.0
var _tuned_pace := 0.0


## Adds one column of a sheet. [param size] is how large the skeleton is, and
## [param blocks] are the collision shapes among this node's children it cannot pass through.
func hang(sheet: SwaySheet, column: int, size: float, blocks: Array[SpringBoneCollision3D]) -> void:
	var last := sheet.rows() - 1
	var hem := sheet.place(column, last).distance_to(sheet.place(column, last + 1))
	hang_chain(sheet, sheet.joint(column, 0), sheet.joint(column, last), hem, size, blocks)


## Adds joints that hang from each other, from the [param first] to the [param last].
## [param hem] is how far the fabric goes on below the last one.
func hang_chain(fabric: SwayFabric, first: StringName, last: StringName, hem: float, size: float, blocks: Array[SpringBoneCollision3D]) -> void:
	var index := setting_count
	setting_count += 1
	_tuning.append(fabric)
	set_root_bone_name(index, first)
	set_end_bone_name(index, last)
	set_extend_end_bone(index, true)
	set_end_bone_direction(index, BONE_DIRECTION_FROM_PARENT)
	set_end_bone_length(index, hem * size)
	set_radius(index, fabric.thickness * size)
	set_enable_all_child_collisions(index, false)
	set_collision_count(index, blocks.size())
	for each in blocks.size():
		set_collision_path(index, each, NodePath(blocks[each].name))


## Call every frame. [param push] is the air's, in the same measure as a fabric's gravity.
func blow(push: Vector3, delta: float) -> void:
	var pace := clampf(delta, 0.0001, LONGEST_FRAME) * TUNED_FOR
	external_force = push * pace
	_usual_pace = lerpf(_usual_pace, pace, SMOOTHING)
	if absf(_usual_pace - _tuned_pace) > _tuned_pace * TOLERANCE:
		_tune(_usual_pace)


## [param pace] is how long a frame is, compared to the frames the settings are meant for.
func _tune(pace: float) -> void:
	_tuned_pace = pace
	for index in _tuning.size():
		var fabric := _tuning[index]
		set_stiffness(index, fabric.stiffness * pace)
		set_gravity(index, fabric.gravity * pace)
		set_drag(index, 1.0 - pow(1.0 - fabric.drag, pace))
