class_name LegRoom
extends SkeletonModifier3D
## Keeps a skirt around the legs after it swung.
##
## Collisions push a joint to the nearest side of a leg, which is often past it, and the leg then
## comes through. Here each column of joints only ever moves straight away from the body. Goes on
## the skeleton, below what swings it.

const LEGS: Array[Array] = [[&"leg_l", &"shin_l", &"foot_l", &"toes_l"], [&"leg_r", &"shin_r", &"foot_r", &"toes_r"]]
## How thick a leg is at each of those joints, with room for the cloth, for a bulk of 1.
const THICK: PackedFloat32Array = [0.120, 0.135, 0.115, 0.080]
## A column also makes room for a leg that stands this far beside it, because the cloth between two
## columns has to pass it too.
const ASIDE := 0.10
## Lifting a joint also raises it, to where the leg may be further out.
const ROUNDS := 4
## Where along each joint the cloth has to clear the legs, because a knee may be between two ends.
const ALONG: PackedFloat32Array = [0.35, 0.7, 1.0]
## A leg that is nearly level counts as no thicker than this many times its thickness.
const SLANT := 1.8
const NEAR := 0.03
## The cloth is cut closer than a leg is thick, which is enough up to the first of these slants (as
## a sine). From the second one on a leg gets all its room, as cloth pulls tight over a raised one.
const STANDING := 0.25
const LIFTED := 0.50
## How far a column goes down for each metre that it swings away.
const LEAST_DOWN := 0.45
## How far it may slip sideways for each metre that it goes down.
const MOST_ASIDE := 0.25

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
	## How much closer than the legs are thick the cloth was cut, for each place along each joint.
	var cut: PackedFloat32Array = []


func _init(skeleton: Skeleton3D, title: StringName, bulk: float) -> void:
	_bulk = bulk
	_hips = skeleton.find_bone(JointTree.HIPS)
	_upright = Transform3D(Basis.IDENTITY, -skeleton.get_bone_global_rest(_hips).origin) * skeleton.get_bone_global_rest(_hips)
	for leg in LEGS:
		_legs.append(PackedInt32Array(leg.map(skeleton.find_bone)))
	var standing := _legs_of(skeleton.get_bone_global_rest)
	while skeleton.find_bone("%s_%d_0" % [title, _columns.size()]) >= 0:
		_columns.append(_read(skeleton, "%s_%d_" % [title, _columns.size()], standing))


func _process_modification_with_delta(_delta: float) -> void:
	var skeleton := get_skeleton()
	var hips := skeleton.get_bone_global_pose(_hips)
	var body := _upright * hips.affine_inverse()
	var legs := _legs_of(func(bone: int) -> Transform3D: return body * skeleton.get_bone_global_pose(bone))
	for column in _columns:
		_lift(skeleton, column, body * hips, legs)


## The joints of both legs in the body's own directions.
func _legs_of(place_of: Callable) -> Array[PackedVector3Array]:
	var legs: Array[PackedVector3Array] = []
	for leg in _legs:
		legs.append(PackedVector3Array(Array(leg).map(func(bone: int) -> Vector3: return place_of.call(bone).origin)))
	return legs


func _lift(skeleton: Skeleton3D, column: Column, above: Transform3D, legs: Array[PackedVector3Array]) -> void:
	for row in column.bones.size():
		var bone := column.bones[row]
		var joint := above * skeleton.get_bone_pose(bone)
		var hanging := joint.basis * column.ends[row]
		var free := _on_its_side(hanging, column)
		for round in ROUNDS:
			var push := 0.0
			for step in ALONG.size():
				var place := joint.origin + free * ALONG[step]
				var room := _reach_of(legs, place, column, column.cut[row * ALONG.size() + step])
				push = maxf(push, (room - place.dot(column.out)) / ALONG[step])
			if push <= 0.0:
				break
			free = (free + column.out * push).normalized() * hanging.length()
		if free != hanging:
			joint.basis = Basis(Quaternion(hanging.normalized(), free.normalized())) * joint.basis
			skeleton.set_bone_pose_rotation(bone, (above.basis.inverse() * joint.basis).get_rotation_quaternion())
		above = joint


## Whoever lies down has the ground beside them, and their skirt would fall past the legs to there.
## A column stays on its own side of them instead, and reaches down along them.
static func _on_its_side(hanging: Vector3, column: Column) -> Vector3:
	var out := maxf(hanging.dot(column.out), 0.0)
	var down := maxf(-hanging.y, out * LEAST_DOWN)
	var aside := clampf(hanging.dot(column.aside), -down * MOST_ASIDE, down * MOST_ASIDE)
	return (column.out * out + column.aside * aside + Vector3.DOWN * down).normalized() * hanging.length()


## How far out the legs are at the height of a place, less the room that is not there when standing.
func _reach_of(legs: Array[PackedVector3Array], place: Vector3, column: Column, cut := 0.0) -> float:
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
				var way := leg[part + 1] - leg[part]
				var reach := thick * _slant(way, column.out) * sqrt(1.0 - beside * beside)
				result = maxf(result, axis.dot(column.out) + reach - cut * _standing(way, column.out))
	return result


## How much thicker a slanted leg is when it is measured level.
static func _slant(way: Vector3, out: Vector3) -> float:
	return minf(sqrt(1.0 + pow(way.dot(out) / maxf(absf(way.y), 0.01), 2.0)), SLANT)


## How much a leg is as it is when standing: 1, or less if it reaches out.
static func _standing(way: Vector3, out: Vector3) -> float:
	return 1.0 - smoothstep(STANDING, LIFTED, way.normalized().dot(out))


## Where between two heights a third one is, or -1.
static func _share_at(from: float, to: float, height: float) -> float:
	if height > maxf(from, to) + NEAR or height < minf(from, to) - NEAR:
		return -1.0
	return 0.5 if absf(to - from) < 0.001 else clampf((height - from) / (to - from), 0.0, 1.0)


func _read(skeleton: Skeleton3D, prefix: String, standing: Array[PackedVector3Array]) -> Column:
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
	for row in column.bones.size():
		var joint := skeleton.get_bone_global_rest(column.bones[row])
		for share in ALONG:
			var place := joint * (column.ends[row] * share)
			column.cut.append(maxf(_reach_of(standing, place, column) - place.dot(column.out), 0.0))
	return column
