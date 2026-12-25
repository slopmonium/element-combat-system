class_name RoyalStone
## What the masons of the Crown carved again and again, wherever its pieces lie now.

const BODY := Color("bba99d")
const ROBE := Color("9c8590")
const GOLD := WorldMaterial.GOLD


## The Crown's emblem as a round boss that faces +Z.
static func seal(m: Masonry, radius: float, moved: Transform3D) -> void:
	m.within(moved, func() -> void:
		m.shape(PartMesh.new().cone(radius, radius * 1.08, radius * 0.22, GOLD, Vector3.ZERO, Vector3(90, 0, 0)))
		m.shape(PartMesh.new().cone(radius * 0.8, radius * 0.8, radius * 0.06, WorldMaterial.DEEP, Vector3(0, 0, radius * 0.11), Vector3(90, 0, 0)))
		m.shape(emblem(Emblem.Id.CROWN, GOLD), Transform3D(Basis.from_scale(Vector3.ONE * radius * 0.6), Vector3(0, 0, radius * 0.16))))


## The top of a throne's back: a slab with three points, and a seal in its middle. It stands
## on its broken edge and faces +Z.
static func throne_crest(m: Masonry, moved: Transform3D) -> void:
	m.within(moved, func() -> void:
		m.trim(Vector3(2.6, 1.0, 0.5), BODY, Vector3(0, 0.45, 0))
		m.trim(Vector3(2.9, 0.22, 0.62), ROBE, Vector3(0, 1.0, 0))
		for point: float in [-1.0, 0.0, 1.0]:
			var high := 0.95 if point == 0.0 else 0.65
			m.shape(PartMesh.new().cone(0.0, 0.3, high, BODY, Vector3(point * 1.1, 1.1 + high / 2.0, 0)))
			m.shape(PartMesh.new().ball(0.13, GOLD, Vector3(point * 1.1, 1.15 + high, 0)))
		seal(m, 0.42, Transform3D(Basis.IDENTITY, Vector3(0, 0.45, 0.28))))


## Bits of the king along a road between two places, given as how far out they are.
static func chips(m: Masonry, land: Emblem.Id, from: float, to: float, seed: int) -> void:
	const COUNT := 34
	var chance := RandomNumberGenerator.new()
	chance.seed = seed
	m.up_close(func() -> void:
		for chip in COUNT:
			var out := lerpf(from, to, chip / (COUNT - 1.0))
			var beside := (1.0 if chance.randf() < 0.5 else -1.0) * chance.randf_range(2.2, 4.0)
			var at := CommonsPlan.spot(land, CommonsRelief.bend(minf(out, CommonsRelief.ROADS_END)) + beside, out)
			var tone := GOLD if chance.randf() < 0.2 else BODY.lerp(ROBE, chance.randf())
			Boulder.raise(m, CommonsStonework.on_ground(at, 0.06), Vector3.ONE * chance.randf_range(0.25, 0.6), chip, tone))


## An emblem, flat and facing +Z, one unit to each side.
static func emblem(which: Emblem.Id, color: Color) -> PartMesh:
	return flat(EmblemGlyph.mesh(which), color)


## Shapes without shared corners, such as emblems and letters, as a part.
static func flat(mesh: Mesh, color: Color) -> PartMesh:
	var part := PartMesh.new()
	for corner in mesh.get_faces():
		part.indices.append(part.vertices.size())
		part.vertices.append(corner)
		part.normals.append(Vector3.BACK)
		part.colors.append(color)
	return part
