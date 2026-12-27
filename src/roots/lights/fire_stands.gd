class_name FireStands
## What holds fire in the Roots: brackets on walls, bowls on the floor, lanterns on chains. Each is
## handed out burning, with its [FlameLook] in it.

const IRON := Portcullis.IRON
const TORCH_HIGH := 2.75
const LANTERN_HIGH := 4.9

static var _shapes: Dictionary[StringName, ArrayMesh] = {}


## Hangs on a wall, with +Z leading away from it.
static func torch(color: Color) -> Node3D:
	var result := _built(&"torch", func() -> PartMesh:
		return PartMesh.new().box(Vector3(0.22, 0.5, 0.08), IRON, Vector3(0, TORCH_HIGH - 0.25, 0.04)) \
			.limb(0.045, 0.75, IRON, Vector3(0, TORCH_HIGH - 0.12, 0.27), Vector3(48, 0, 0)) \
			.cone(0.17, 0.09, 0.26, IRON.lightened(0.12), Vector3(0, TORCH_HIGH + 0.12, 0.5)))
	return _lit(result, color, Vector3(0, TORCH_HIGH + 0.18, 0.5), 0.8, 12.0, 12.0)


static func bowl(color: Color) -> Node3D:
	var result := _built(&"bowl", func() -> PartMesh:
		var part := PartMesh.new().cone(0.86, 0.4, 0.42, IRON.lightened(0.12), Vector3.UP * 0.95).cone(0.92, 0.92, 0.08, IRON.lightened(0.22), Vector3.UP * 1.15)
		for leg in 3:
			var turned := Basis(Vector3.UP, TAU * leg / 3.0)
			part.limb(0.07, 1.1, IRON, turned * Vector3(0, 0.5, 0.45), Vector3(-16, 120.0 * leg, 0))
		return part)
	return _lit(result, color, Vector3.UP * 1.05, 1.9, 17.0, 17.0)


## Hangs from a ceiling [param high] metres above the floor.
static func lantern(color: Color, high: float) -> Node3D:
	var result := _built(&"lantern_%.1f" % high, func() -> PartMesh:
		var part := PartMesh.new().cone(0.1, 0.62, 0.35, IRON.lightened(0.08), Vector3.UP * (LANTERN_HIGH + 1.15)).cone(0.6, 0.45, 0.14, IRON.lightened(0.08), Vector3.UP * LANTERN_HIGH)
		for bar in 6:
			part.box(Vector3(0.06, 1.05, 0.06), IRON, Vector3(0, LANTERN_HIGH + 0.5, 0) + Vector3(0.5, 0, 0).rotated(Vector3.UP, TAU * bar / 6.0))
		for link in ceili((high - LANTERN_HIGH - 1.3) / 0.3):
			part.box(Vector3(0.16, 0.3, 0.06), IRON, Vector3(0, LANTERN_HIGH + 1.42 + link * 0.3, 0), Vector3(0, 90.0 * (link % 2), 0))
		return part)
	return _lit(result, color, Vector3.UP * (LANTERN_HIGH + 0.08), 0.85, 15.0, 13.0)


## Burns in the mouth of an oven, with +Z leading out of it.
static func oven(color: Color) -> Node3D:
	return _lit(Node3D.new(), color, Vector3(0, 0.6, 0.15), 1.1, 11.0, 11.0)


static func _built(title: StringName, build: Callable) -> Node3D:
	if title not in _shapes:
		_shapes[title] = build.call().mesh()
	return RoomDevice.seen(_shapes[title], WorldMaterial.stone(0.0))


static func _lit(stand: Node3D, color: Color, at: Vector3, size: float, reach: float, energy: float) -> Node3D:
	var flame := FlameLook.new(color, reach, LampStrength.of(energy))
	flame.position = at
	flame.size = size
	stand.add_child(flame)
	return stand
