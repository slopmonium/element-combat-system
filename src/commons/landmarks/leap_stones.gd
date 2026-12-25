class_name LeapStones
extends StaticBody3D
## Small floating rocks beyond the rim of the Swift's Downs, each a little further from the one
## before. Someone left their boots on the last one.

const LAND := Emblem.Id.SWIFT
## Across, out, height, and radius. The jumps between them get longer and longer.
const STONES: Array[Vector4] = [
	Vector4(0.5, 207.6, 0.1, 2.5), Vector4(4.0, 214.3, 0.5, 2.1), Vector4(1.5, 221.9, 0.2, 1.9), Vector4(-4.2, 229.0, -0.1, 1.8),
	Vector4(-3.0, 238.4, -0.5, 1.7), Vector4(3.4, 246.6, -1.0, 1.7), Vector4(4.6, 257.8, -1.8, 2.0),
]
const LEATHER := Color("8a5a44")


func _ready() -> void:
	collision_layer = Stonework.LAYERS
	collision_mask = 0
	Stonework.show(self, "commons_leap_boots", Stonework.once(_boots), WorldMaterial.stone(0.0))
	_show(ReadyMade.take("commons_leap_turf", func() -> Mesh: return _all(_turf).mesh()), WorldMaterial.turf())
	_show(ReadyMade.take("commons_leap_rock", func() -> Mesh: return _all(_rock).mesh()), WorldMaterial.cliff(0.4, 3.0))
	var collider := CollisionShape3D.new()
	collider.shape = ReadyMade.take("commons_leap_solid", _solid)
	add_child(collider)


## The middle of a stone's upper side.
static func place(index: int) -> Vector3:
	var stone := STONES[index]
	var at := CommonsPlan.spot(LAND, stone.x, stone.y)
	return Vector3(at.x, stone.z, at.y)


## How far one has to jump to get to a stone, from the one before or from the rim.
static func gap(index: int) -> float:
	var here := place(index) * Vector3(1, 0, 1)
	if index == 0:
		return here.length() - CommonsPlan.shape().edge(Vector2(here.x, here.z).angle()) - STONES[0].w
	return here.distance_to(place(index - 1) * Vector3(1, 0, 1)) - STONES[index].w - STONES[index - 1].w


static func _shape(index: int) -> IslandShape:
	var radius := STONES[index].w
	var shape := IslandShape.new(radius, radius * 1.7, 70 + index)
	shape.columns = 20
	shape.raggedness = 0.5
	return shape


static func _turf(index: int) -> PartMesh:
	return _shape(index).turf_part()


## Reaching up under the turf, or one would see through between them from close by.
static func _rock(index: int) -> PartMesh:
	return PartMesh.new().merge(_shape(index).rock_part(), Transform3D(Basis.from_scale(Vector3(0.93, 1.0, 0.93)), Vector3.UP * 0.3))


static func _all(kind: Callable) -> PartMesh:
	var all := PartMesh.new()
	for index in STONES.size():
		all.merge(kind.call(index), Transform3D(Basis.IDENTITY, place(index) + Vector3.UP * 0.14))
	return all


static func _solid() -> ConcavePolygonShape3D:
	var faces: PackedVector3Array = []
	for part: PartMesh in [_all(_turf), _all(_rock)]:
		for corner in part.indices:
			faces.append(part.vertices[corner])
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(faces)
	shape.backface_collision = true
	return shape


func _show(mesh: Mesh, material: Material) -> void:
	var seen := MeshInstance3D.new()
	seen.mesh = mesh
	seen.material_override = material
	add_child(seen)


## Side by side at the outer edge of the last stone, their tips toward the open sky.
static func _boots(m: Masonry) -> void:
	var out := Emblem.direction(LAND)
	var ahead := Vector3(out.x, 0, out.y)
	m.within(Transform3D(Basis.looking_at(ahead), place(STONES.size() - 1) + ahead * 1.05), func() -> void:
		for side: float in [-1.0, 1.0]:
			m.at(Vector3(side * 0.13, 0.02, 0.06 if side > 0.0 else 0.0), side * -7.0, func() -> void: _boot(m, side)))


## Low and worn, its shaft folded over.
static func _boot(m: Masonry, side: float) -> void:
	var foot: PackedVector3Array = [Vector3(0, 0.07, 0.10), Vector3(0, 0.085, 0.02), Vector3(0, 0.08, -0.09), Vector3(0, 0.065, -0.19), Vector3(0, 0.055, -0.235)]
	m.shape(PartMesh.new().sweep(foot, [0.06, 0.075, 0.075, 0.066, 0.03], LEATHER, Vector3.UP, 0.85, 9))
	var sole: PackedVector3Array = [Vector3(0, 0.014, 0.13), Vector3(0, 0.014, 0.0), Vector3(0, 0.014, -0.13), Vector3(0, 0.014, -0.25)]
	m.shape(PartMesh.new().sweep(sole, [0.055, 0.075, 0.085, 0.04], LEATHER.darkened(0.45), Vector3.UP, 0.25, 8))
	m.shape(PartMesh.new().loft([[0.06, 0.066, 0.072, -0.045], [0.16, 0.068, 0.07, -0.05], [0.27, 0.08, 0.082, -0.055, side * 0.01], [0.31, 0.1, 0.1, -0.055, side * 0.012], [0.25, 0.108, 0.108, -0.055, side * 0.012]], LEATHER, 11, [LEATHER, LEATHER, LEATHER.lightened(0.05), LEATHER.lightened(0.18), LEATHER.lightened(0.12)]))
	m.shape(PartMesh.new().cone(0.098, 0.098, 0.01, LEATHER.darkened(0.7), Vector3(0, 0.3, 0.055)))
