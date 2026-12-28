class_name SculptedDrape
extends SkeletonModifier3D
## Drapes one piece of clothing or hair over a sculpted body: takes the body's pose to a [Weave] and
## turns the cloth's joints to where that goes. Goes on the skeleton.

## Parts of the body: the joints it lies between, and how thick it is at both.
const LIMBS: Dictionary[StringName, Array] = {
	&"chest": [&"torso", &"neck", 0.118, 0.095], &"seat": [&"hips", &"torso", 0.128, 0.112],
	&"thigh_l": [&"leg_l", &"shin_l", 0.080, 0.068], &"thigh_r": [&"leg_r", &"shin_r", 0.088, 0.070],
	&"calf_l": [&"shin_l", &"foot_l", 0.066, 0.042], &"calf_r": [&"shin_r", &"foot_r", 0.066, 0.042],
	&"foot_l": [&"foot_l", &"toes_l", 0.046, 0.040], &"foot_r": [&"foot_r", &"toes_r", 0.046, 0.040],
	&"arm_l": [&"arm_l", &"fore_l", 0.058, 0.050], &"arm_r": [&"arm_r", &"fore_r", 0.058, 0.050],
	&"fore_l": [&"fore_l", &"hand_l", 0.052, 0.070], &"fore_r": [&"fore_r", &"hand_r", 0.052, 0.070],
}
## The room between two joints, that cloth stays out of.
const BETWEEN: Dictionary[StringName, Array] = {&"knees": [&"shin_l", &"shin_r", 0.050, 0.050], &"ankles": [&"foot_l", &"foot_r", 0.035, 0.035]}
## What hangs down the back lies on this. The place between the shoulders, seen from the torso's joint.
const BACK := &"back"
const SHOULDERS := Vector3(0, 0.30, -0.06)
## The rim of a hood that was put down is this far above the torso's joint. From there it slopes
## away from the back, by so many degrees.
const HOOD_RIM := 0.50
const HOOD_SLOPE := 20.0
## A jump this far in one frame is a new place, not movement.
const TELEPORT := 1.5
const LONGEST_STEP := 1.0 / 30.0
## What the air does, in metres a second for each second.
const WIND_CAUGHT := 1.6

## A direction shorter than this says nothing.
const MEANT := 0.2

var weave: Weave
## From 0 to 1, how far its wings are open, if it has any.
var opened := 0.0
## From 0 to 1, how far it can stream up over the body, as in a fall.
var freed := 0.0

var _fabric: DrapeFabric
var _bones: PackedInt32Array = [] # column by column
var _ends_at: PackedVector3Array = [] # of each joint, seen from itself
var _parent: int
var _to_parent: Transform3D # from the skeleton to the parent joint, both as modelled
var _shape: PackedVector3Array = [] # as modelled, seen from the parent joint
var _wings: PackedVector3Array = [] # the same with its wings open, or empty
var _outward: PackedVector3Array = [] # the same for each column's way out
var _faces: PackedVector3Array = [] # where the cloth faces at each joint, seen from the joint
var _limbs: Array[LimbLayer] = []
var _ends: Array[PackedInt32Array] = []
var _layers: Array[DrapeLayer] = []
var _back: BackLayer
var _hood: BackLayer
var _torso: int
var _under: WeaveLayer
var _under_parent: int
var _last_place: Transform3D
var _asleep := true


## [param under] is what it lies on besides the body, or null.
func _init(skeleton: Skeleton3D, fabric: DrapeFabric, bulk: float, under: SculptedDrape) -> void:
	_fabric = fabric
	_parent = skeleton.get_bone_parent(skeleton.find_bone("%s_0_0" % fabric.title))
	_to_parent = skeleton.get_bone_global_rest(_parent).affine_inverse()
	var columns := _read_shape(skeleton)
	var modelled := PackedVector3Array(Array(_shape).map(func(place: Vector3) -> Vector3: return _to_parent.affine_inverse() * place))
	weave = Weave.new(fabric, modelled, columns, _is_closed(columns))
	if fabric.widest > 0.0:
		_read_faces(skeleton)
	if fabric.wings:
		for place in fabric.wings.opened(modelled, columns):
			_wings.append(_to_parent * place)
	_torso = skeleton.find_bone(JointTree.TORSO)
	for title in fabric.lies_on:
		if title == BACK:
			_back = BackLayer.new()
			continue
		var limb: Array = LIMBS.get(title, BETWEEN.get(title))
		_limbs.append(LimbLayer.new(limb[2] * bulk, limb[3] * bulk, fabric.deepest, fabric.spread, BETWEEN.has(title)))
		_ends.append(PackedInt32Array([skeleton.find_bone(limb[0]), skeleton.find_bone(limb[1])]))
	_layers.assign(_limbs)
	if _back:
		_layers.append(_back)
	if fabric.hood > 0.0:
		_hood = BackLayer.new()
		_layers.append(_hood)
	if under:
		_under_parent = under._parent
		_under = WeaveLayer.new(under.weave, _upright(skeleton.get_bone_global_rest(_under_parent), skeleton, _under_parent))
		_layers.append(_under)


func _process_modification_with_delta(delta: float) -> void:
	var skeleton := get_skeleton()
	if not skeleton.is_visible_in_tree():
		_asleep = true
		return
	var place := skeleton.get_global_transform_interpolated()
	var parent := skeleton.get_bone_global_pose(_parent)
	var shape := PackedVector3Array(_shape)
	for point in shape.size():
		shape[point] = parent * (shape[point].lerp(_wings[point], opened) if _wings else shape[point])
	var up := (place.basis.inverse() * Vector3.UP).normalized()
	if _asleep or place.origin.distance_to(_last_place.origin) > TELEPORT:
		weave.settle(shape)
		_last_place = place
		_asleep = false
	_move_layers(skeleton, parent, up)
	weave.sides = _sides_of(parent)
	weave.opened = opened if _wings else 0.0
	weave.freed = freed
	var push := place.basis.inverse() * (Wind.at(place.origin) * WIND_CAUGHT + Vector3.DOWN * _fabric.gravity)
	var shift := place.affine_inverse() * _last_place
	_last_place = place
	if delta > 0.0:
		weave.step(minf(delta, LONGEST_STEP), shape, shift, push, up, _layers)
	_turn_joints(skeleton, parent)


## Along the hem, for each column.
func _sides_of(parent: Transform3D) -> PackedVector3Array:
	var upright := parent.basis * _to_parent.basis * Vector3.UP
	var sides := PackedVector3Array(_outward)
	for column in sides.size():
		sides[column] = (parent.basis * _outward[column]).cross(upright).normalized()
	return sides


func _move_layers(skeleton: Skeleton3D, parent: Transform3D, up: Vector3) -> void:
	var outward := PackedVector3Array(_outward)
	for column in outward.size():
		outward[column] = (parent.basis * outward[column]).normalized()
	for limb in _limbs.size():
		_limbs[limb].move(skeleton.get_bone_global_pose(_ends[limb][0]).origin, skeleton.get_bone_global_pose(_ends[limb][1]).origin, outward, up)
	var torso := _upright(skeleton.get_bone_global_pose(_torso), skeleton, _torso)
	if _back:
		_back.move(torso.translated_local(SHOULDERS), outward)
	if _hood:
		_hood.move(torso * Transform3D(Basis(Vector3.RIGHT, deg_to_rad(HOOD_SLOPE)), Vector3(0, HOOD_RIM, -_fabric.hood)), outward)
	if _under:
		_under.move(_upright(skeleton.get_bone_global_pose(_under_parent), skeleton, _under_parent))


## A joint's place, turned so that it is the skeleton's own directions when the joint is as modelled.
static func _upright(pose: Transform3D, skeleton: Skeleton3D, bone: int) -> Transform3D:
	return pose * Transform3D(skeleton.get_bone_global_rest(bone).basis.inverse(), Vector3.ZERO)


func _turn_joints(skeleton: Skeleton3D, parent: Transform3D) -> void:
	var rows := weave.size - 1
	var above := parent
	for bone in _bones.size():
		if bone % rows == 0:
			above = parent
		var joint := above * skeleton.get_bone_rest(_bones[bone])
		var point := bone + bone / rows
		var hanging := (joint.basis * _ends_at[bone]).normalized()
		var wanted := (weave.points[point + 1] - weave.points[point]).normalized()
		joint.basis = Basis(Quaternion(hanging, wanted)) * joint.basis
		if _faces:
			var facing := joint.basis * _faces[bone]
			joint.basis = Basis(wanted, _turned(facing, weave.facing(point), wanted)) * joint.basis
		skeleton.set_bone_pose_rotation(_bones[bone], (above.basis.inverse() * joint.basis).get_rotation_quaternion())
		above = joint


## How far to turn a joint around its own direction, so that it faces where the cloth does. Without
## this a fold would only bend, and what is sewn on its inside would come out on the other side.
static func _turned(facing: Vector3, cloth: Vector3, along: Vector3) -> float:
	var from := facing.slide(along)
	var to := cloth.slide(along)
	return from.signed_angle_to(to, along) if from.length() > MEANT and to.length() > MEANT else 0.0


## Where the cloth faces as it was modelled. Goes after the weave, which has not moved yet.
func _read_faces(skeleton: Skeleton3D) -> void:
	var rows := weave.size - 1
	for bone in _bones.size():
		_faces.append(skeleton.get_bone_global_rest(_bones[bone]).basis.inverse() * weave.facing(bone + bone / rows))


## Fills in bones, shape and ways out. Returns the number of columns.
func _read_shape(skeleton: Skeleton3D) -> int:
	var columns := 0
	while skeleton.find_bone("%s_%d_0" % [_fabric.title, columns]) >= 0:
		var column: PackedInt32Array = []
		while skeleton.find_bone("%s_%d_%d" % [_fabric.title, columns, column.size()]) >= 0:
			column.append(skeleton.find_bone("%s_%d_%d" % [_fabric.title, columns, column.size()]))
		for bone in column:
			_shape.append(_to_parent * skeleton.get_bone_global_rest(bone).origin)
			if bone != column[0]:
				_ends_at.append(skeleton.get_bone_rest(bone).origin)
		# The hem is about as far below the last joint as that is below the one before.
		_ends_at.append(Vector3(0, _ends_at[-1].length(), 0))
		_shape.append(_to_parent * skeleton.get_bone_global_rest(column[-1]) * _ends_at[-1])
		var out := _to_parent.affine_inverse() * _shape[-1] - skeleton.get_bone_global_rest(_parent).origin
		_outward.append(_to_parent.basis * Vector3(out.x, 0, out.z).normalized())
		_bones.append_array(column)
		columns += 1
	return columns


## Whether the last column has the first one beside it, like any other.
func _is_closed(columns: int) -> bool:
	var size := _shape.size() / columns
	return columns > 2 and _shape[-1].distance_to(_shape[size - 1]) < 1.6 * _shape[size * 2 - 1].distance_to(_shape[size - 1])
