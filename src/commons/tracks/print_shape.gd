class_name PrintShape
## What feet leave in the ground: dark, flat hollows that lie at the origin and point to -Z.

const SIDES := 7


## Half as wide and long as [param size] says.
static func _hollow(part: PartMesh, at: Vector2, size: Vector2, tone: Color, turn := 0.0) -> void:
	var first := part.vertices.size()
	var edge := tone.lightened(0.10)
	part.vertices.append(Vector3(at.x, 0, at.y))
	part.colors.append(tone.darkened(0.12))
	for side in SIDES:
		var way := (Vector2.from_angle(TAU * side / SIDES) * size).rotated(turn) + at
		part.vertices.append(Vector3(way.x, 0, way.y))
		part.colors.append(edge)
		part.indices.append_array([first, first + 1 + side, first + 1 + (side + 1) % SIDES])
	for corner in SIDES + 1:
		part.normals.append(Vector3.UP)


## A broad pad with three long claws in front.
static func beast(part: PartMesh, size: float, tone: Color) -> void:
	_hollow(part, Vector2(0, 0.08) * size, Vector2(0.33, 0.27) * size, tone)
	for claw: float in [-1.0, 0.0, 1.0]:
		_hollow(part, Vector2(claw * 0.24, -0.30 - 0.06 * (1.0 - absf(claw))) * size, Vector2(0.075, 0.17) * size, tone, claw * 0.22)


static func paw(part: PartMesh, size: float, tone: Color) -> void:
	_hollow(part, Vector2(0, 0.03) * size, Vector2(0.055, 0.045) * size, tone)
	for toe in 4:
		var aside := toe - 1.5
		_hollow(part, Vector2(aside * 0.036, -0.055 + absf(aside) * 0.014) * size, Vector2(0.018, 0.026) * size, tone)


static func boot(part: PartMesh, side: float, tone: Color) -> void:
	_hollow(part, Vector2(side * 0.01, -0.09), Vector2(0.066, 0.115), tone)
	_hollow(part, Vector2(0, 0.12), Vector2(0.05, 0.055), tone)


## Small, with the great toe on its inner side.
static func bare_foot(part: PartMesh, side: float, tone: Color) -> void:
	_hollow(part, Vector2(0, -0.035), Vector2(0.040, 0.045), tone)
	_hollow(part, Vector2(side * 0.008, 0.05), Vector2(0.028, 0.045), tone)
	for toe in 5:
		var share := toe / 4.0
		_hollow(part, Vector2(side * lerpf(-0.030, 0.036, share), -0.098 + 0.030 * share * share), Vector2.ONE * lerpf(0.0155, 0.009, share), tone)
