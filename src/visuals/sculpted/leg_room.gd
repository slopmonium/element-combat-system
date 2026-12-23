class_name LegRoom
extends SkeletonModifier3D
## Lifts a skirt over the legs after it swung.
##
## Collisions push a joint to the nearest side of a leg, which is often past it, and the leg then
## comes through. Here each column of joints only ever moves straight away from the body. Goes on
## the skeleton, below what swings it.

const LEGS: Array[Array] = [[&"leg_l", &"shin_l", &"foot_l", &"toes_l"], [&"leg_r", &"shin_r", &"foot_r", &"toes_r"]]
## How thick a leg is at each of those joints, with room for the cloth, for a bulk of 1.
const THICK: PackedFloat32Array = [0.110, 0.100, 0.080, 0.060]
## A column also makes room for a leg that stands this far beside it, because the cloth between two
## columns has to pass it too.
const ASIDE := 0.10
## Lifting a joint also raises it, to where the leg may be further out.
const ROUNDS := 2
const NEAR := 0.03

var _bulk: float
var _hips: int
var _upright: Transform3D # from the hips' own directions to the body's
var _legs: Array[PackedInt32Array] = []
var _columns: Array[Column] = []


class Column:
	var bones: PackedInt32Array = []
	## Where each joint ends, seen from itself.
	var ends: PackedVector3Array = []
	## Away from the body.
	var out: Vector3
	var aside: Vector3


func _init(skeleton: Skeleton3D, title: StringName, bulk: float) -> void:
	_bulk = bulk
	_hips = skeleton.find_bone(JointTree.HIPS)
	_upright = Transform3D(Basis.IDENTITY, -skeleton.get_bone_global_rest(_hips).origin) * skeleton.get_bone_global_rest(_hips)
	for leg in LEGS:
		_legs.append(PackedInt32Array(leg.map(skeleton.find_bone)))
	while skeleton.find_bone("%s_%d_0" % [title, _columns.size()]) >= 0:
		_columns.append(_read(skeleton, "%s_%d_" % [title, _columns.size()]))


func _process_modification_with_delta(_delta: float) -> void:
	var skeleton := get_skeleton()
	var hips := skeleton.get_bone_global_pose(_hips)
	var body := _upright * hips.affine_inverse()
	var legs: Array[PackedVector3Array] = []
	for leg in _legs:
		var places: PackedVector3Array = []
		for bone in leg:
			places.append(body * skeleton.get_bone_global_pose(bone).origin)
		legs.append(places)
	for column in _columns:
		_lift(skeleton, column, body * hips, legs)


func _lift(skeleton: Skeleton3D, column: Column, above: Transform3D, legs: Array[PackedVector3Array]) -> void:
	for row in column.bones.size():
		var bone := column.bones[row]
		var joint := above * skeleton.get_bone_pose(bone)
		var hanging := joint.basis * column.ends[row]
		var free := hanging
		for round in ROUNDS:
			var end := joint.origin + free
			var push := _reach_of(legs, end, column) - end.dot(column.out)
			if push <= 0.0:
				break
			free = (free + column.out * push).normalized() * hanging.length()
		if free != hanging:
			joint.basis = Basis(Quaternion(hanging.normalized(), free.normalized())) * joint.basis
			skeleton.set_bone_pose_rotation(bone, (above.basis.inverse() * joint.basis).get_rotation_quaternion())
		above = joint


## How far out the legs are at the height of a place.
func _reach_of(legs: Array[PackedVector3Array], place: Vector3, column: Column) -> float:
	var result := -INF
	for leg in legs:
		for part in leg.size() - 1:
			var share := _share_at(leg[part].y, leg[part + 1].y, place.y)
			if share < 0.0:
				continue
			var axis := leg[part].lerp(leg[part + 1], share)
			var thick := lerpf(THICK[part], THICK[part + 1], share) * _bulk
			var beside := absf((axis - place).dot(column.aside)) / (thick + ASIDE)
			if beside < 1.0:
				result = maxf(result, axis.dot(column.out) + thick * sqrt(1.0 - beside * beside))
	return result


## Where between two heights a third one is, or -1.
static func _share_at(from: float, to: float, height: float) -> float:
	if height > maxf(from, to) + NEAR or height < minf(from, to) - NEAR:
		return -1.0
	return 0.5 if absf(to - from) < 0.001 else clampf((height - from) / (to - from), 0.0, 1.0)


func _read(skeleton: Skeleton3D, prefix: String) -> Column:
	var column := Column.new()
	while skeleton.find_bone(prefix + str(column.bones.size())) >= 0:
		column.bones.append(skeleton.find_bone(prefix + str(column.bones.size())))
	for row in range(1, column.bones.size()):
		column.ends.append(skeleton.get_bone_rest(column.bones[row]).origin)
	# The hem is about as far below the last joint as that is below the one before.
	column.ends.append(Vector3(0, column.ends[-1].length(), 0))
	var last := skeleton.get_bone_global_rest(column.bones[-1]).origin - skeleton.get_bone_global_rest(_hips).origin
	column.out = Vector3(last.x, 0, last.z).normalized()
	column.aside = column.out.cross(Vector3.UP)
	return column
