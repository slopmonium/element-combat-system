class_name Crystals
## The shapes that the Homestead's crystal breaks into. They hold the emblem's colour.

const SIDES := 6
const BODY := Color(0.84, 0.46, 0.67)
const GLEAM := Color(1.0, 0.64, 0.84)
## Those of a cluster: how far out they stand, how far they lean out in degrees, how long they are.
const CLUSTER: Array[Vector3] = [Vector3(0.0, 4.0, 1.0), Vector3(0.34, 24.0, 0.72), Vector3(0.40, 30.0, 0.60), Vector3(0.36, 26.0, 0.80), Vector3(0.44, 34.0, 0.52), Vector3(0.38, 28.0, 0.66)]


## One that is pointed at both ends, 1 metre long, around its own middle.
static func splinter() -> PartMesh:
	return _cut([[-0.5, 0.0, 0.0], [-0.22, 0.13, 0.13], [0.16, 0.16, 0.16], [0.5, 0.0, 0.0]])


## Several that grow out of the ground in a circle of 1 metre around the origin.
static func cluster() -> PartMesh:
	var stem := _cut([[-0.05, 0.11, 0.11], [0.62, 0.16, 0.16], [1.0, 0.0, 0.0]])
	var result := PartMesh.new()
	for index in CLUSTER.size():
		var one := CLUSTER[index]
		var turned := Basis(Vector3.UP, index * TAU / (CLUSTER.size() - 1))
		var leaning := turned * Basis(Vector3.RIGHT, deg_to_rad(one.y)) * Basis.from_scale(Vector3.ONE * one.z)
		result.merge(stem, Transform3D(leaning, turned * Vector3.BACK * one.x))
	return result


static func _cut(profile: Array) -> PartMesh:
	var tones: Array[Color] = []
	for index in profile.size():
		tones.append(Color(BODY.lerp(GLEAM, float(index) / profile.size()), FigurePaint.tint().a))
	return PartMesh.new().loft(profile, tones[0], SIDES, tones).faceted()
