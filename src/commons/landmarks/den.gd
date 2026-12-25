class_name Den
extends CommonsStonework
## A hollow between boulders at the foot of a ridge. Something lives there that sorts the bones
## of its meals by size.

const LAND := Emblem.Id.FANG
## Across and out in its land, and which way it opens.
const AT := Vector2(-49.5, 122.5)
const OPENS := Vector2(0.97, 0.24)
const BONE := Color("d9cab2")
const OLD := Color("b7a48f")
const STRAW: Array[Color] = [Color("c9a765"), Color("a98a55"), Color("8f7a52")]
## Where the boulders are, seen from the opening at +Z, and how large: x, z, width and height.
const WALL: Array[Vector4] = [
	Vector4(-6.4, 3.6, 3.0, 2.6), Vector4(-7.0, 0.4, 4.2, 4.6), Vector4(-6.0, -3.6, 4.4, 6.0), Vector4(-2.4, -6.6, 4.6, 5.4),
	Vector4(2.6, -6.4, 4.4, 6.2), Vector4(6.1, -3.4, 4.6, 5.6), Vector4(7.0, 0.6, 3.8, 3.8), Vector4(6.6, 3.9, 2.8, 2.2),
	Vector4(-7.6, 5.7, 1.5, 1.1), Vector4(8.0, 5.8, 1.8, 1.3),
]


## Its floor is at 0, and it opens toward +Z.
static func place() -> Transform3D:
	var way := CommonsPlan.spot(LAND, OPENS.x, OPENS.y).normalized()
	var at := CommonsPlan.spot(LAND, AT.x, AT.y)
	return Transform3D(Basis(Vector3.UP, atan2(way.x, way.y)), Vector3(at.x, HeightGrid.surface(at), at.y))


## On the ground, in the measures of the den.
static func low(x: float, z: float, up := 0.0) -> Vector3:
	var seen := place() * Vector3(x, 0, z)
	return Vector3(x, HeightGrid.surface(Vector2(seen.x, seen.z)) - place().origin.y + up, z)


func _mossiness() -> float:
	return 0.4


func _raise(m: Masonry) -> void:
	m.within(place(), func() -> void:
		for index in WALL.size():
			var rock := WALL[index]
			Boulder.raise(m, low(rock.x, rock.y, rock.w * 0.22), Vector3(rock.z, rock.w * 1.3, rock.z * 1.1), 40 + index * 3, WorldMaterial.WORN.lerp(WorldMaterial.DEEP, fmod(index * 0.37, 1.0)), true)
		# One fell across the others and lies over the back like a roof.
		m.body(_slab(Vector3(10.4, 1.5, 5.2)), Transform3D(Basis.from_euler(Vector3(0.10, 0.12, -0.07)), low(0.3, -5.2, 4.75)))
		m.up_close(func() -> void:
			_bed(m)
			_bones(m)
			_keepsake(m)))


## A flat rock with broken edges.
static func _slab(size: Vector3) -> PartMesh:
	var box := BoxMesh.new()
	box.subdivide_width = 4
	box.subdivide_depth = 2
	var noise := FastNoiseLite.new()
	noise.seed = 5
	noise.frequency = 0.8
	var slab := PartMesh.new().add(box, WorldMaterial.WORN.lerp(WorldMaterial.DEEP, 0.5), Vector3.ZERO)
	for index in slab.vertices.size():
		var at := slab.vertices[index]
		var pinched := 1.0 - 0.55 * pow(absf(at.x) * 2.0, 4.0) * (0.5 + 0.5 * signf(at.y))
		var stray := Vector3(noise.get_noise_3dv(at * 5.0), noise.get_noise_3dv(at * 5.0 + Vector3.ONE * 9.0) * 0.5, noise.get_noise_3dv(at * 5.0 - Vector3.ONE * 7.0)) * 0.32
		slab.vertices[index] = (at * Vector3(1, pinched, 1.0 - 0.3 * at.x * at.x) + stray * Vector3(0.5, 1.0, 0.9)) * size
	return slab.faceted()


## Straw and twigs, pressed down in the middle.
func _bed(m: Masonry) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = 6
	for blade in 150:
		var angle := chance.randf() * TAU
		var out := sqrt(chance.randf_range(0.15, 1.0)) * 2.7
		var at := low(cos(angle) * out, sin(angle) * out - 1.5, 0.03 + 0.10 * smoothstep(1.4, 2.6, out) * chance.randf())
		var way := Vector3.RIGHT.rotated(Vector3.UP, -angle + PI / 2.0 + chance.randfn(0.0, 0.45)) * chance.randf_range(0.25, 0.6)
		m.shape(PartMesh.new().sweep([at - way, at + way + Vector3.UP * chance.randf_range(0.0, 0.07)], [0.022, 0.014], STRAW[blade % STRAW.size()], Vector3.UP, 0.5, 3))


## In two rows, the largest at the back. Nothing lies out of its turn.
func _bones(m: Masonry) -> void:
	var z := -2.9
	for number in 15:
		var size := 2.0 * pow(0.84, number)
		z += size * 0.13
		m.within(Transform3D(Basis(Vector3.UP, 0.05 * sin(number * 2.3)).scaled(Vector3.ONE * size), low(-4.0 + size * 0.12, z, -0.01)), func() -> void:
			m.shape(Carving.part("long_bone", [BONE if number % 3 else OLD])))
		z += size * 0.13 + 0.05
	z = -2.6
	for number in 10:
		var size := 1.25 * pow(0.79, number)
		z += size * 0.42
		m.within(Transform3D(Basis(Vector3.UP, -PI / 2.0 + 0.06 * sin(number * 1.7)).scaled(Vector3.ONE * size), low(4.0 - size * 0.1, z, -0.01)), func() -> void:
			m.shape(Carving.part("small_skull", [BONE, OLD])))
		z += size * 0.42 + 0.05


## At the end of the row lies something that is no bone.
func _keepsake(m: Masonry) -> void:
	m.within(Transform3D(Basis.IDENTITY, low(-3.9, 2.6, 0.02)), func() -> void:
		Posy.hold(m, Vector3.ZERO, 5, 4, Vector3(1, 0, 0.15).normalized()))
