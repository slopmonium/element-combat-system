class_name HeadBuilder
## The head and face, or the mask over it. Built around the chin.

const SIZE := 1.2
const CHIN := Transform3D(Basis(Vector3(SIZE, 0, 0), Vector3(0, SIZE, 0), Vector3(0, 0, SIZE)), Vector3(0, 0.045, -0.012))
## The side of the square the face texture covers.
const FACE := 0.17

const SKULL := [
	[0.0, 0.012, 0.010, -0.058], [0.008, 0.030, 0.028, -0.044], [0.03, 0.053, 0.058, -0.022], [0.06, 0.072, 0.080, -0.006],
	[0.095, 0.084, 0.093, 0.0], [0.13, 0.089, 0.099, 0.003], [0.165, 0.086, 0.096, 0.005], [0.195, 0.071, 0.080, 0.006],
	[0.22, 0.044, 0.050, 0.006], [0.232, 0.002, 0.002, 0.006],
]


static func add(body: SkinnedBody, look: FigureDefinition) -> void:
	var skin := FigurePaint.skin(look.skin)
	body.painted(FigureRig.HEAD, _placed(PartMesh.new().loft(SKULL, skin, 26)), _unwrap)
	var extras := PartMesh.new()
	for side: float in [-1.0, 1.0]:
		extras.strand(Vector3(0.080 * side, 0.066, 0.008), Vector3(0.094 * side, 0.09, 0.012), Vector3(0.098 * side, 0.118, 0.026), 0.017, skin, Vector3(side, 0, -0.4), 0.45, 0.6)
	extras.strand(Vector3(0, 0.074, -0.086), Vector3(0, 0.062, -0.095), Vector3(0, 0.054, -0.088), 0.006, skin, Vector3(0, 0, -1), 0.9, 0.4)
	if look.masked:
		_add_mask(extras, look)
	body.rigid(FigureRig.HEAD, _placed(extras))


## Moves a part from chin coordinates to the head joint's.
static func _placed(part: PartMesh) -> PartMesh:
	return PartMesh.new().merge(part, CHIN)


## Projects the face from the front. What is behind the ears runs on past the edge.
static func _unwrap(at: Vector3) -> Vector2:
	var chin := CHIN.affine_inverse() * at
	var across := chin.x / FACE
	if chin.z > 0.0:
		across = signf(chin.x + 0.0001) * (1.08 - absf(across))
	return Vector2(0.5 + across, 1.0 - chin.y / FACE)


## A smooth porcelain mask with glowing slits.
static func _add_mask(part: PartMesh, look: FigureDefinition) -> void:
	var porcelain := FigurePaint.cloth(look.metal.lightened(0.15))
	var rows := SKULL.slice(0, 8).map(func(row: Array) -> Array: return [row[0] - 0.006, row[1] + 0.009, row[2] + 0.012, row[3]])
	part.shell(rows, -82.0, 164.0, porcelain, FigurePaint.cloth(look.under), 16)
	for side: float in [-1.0, 1.0]:
		part.strand(Vector3(0.016 * side, 0.082, -0.108), Vector3(0.04 * side, 0.083, -0.104), Vector3(0.066 * side, 0.103, -0.078), 0.0105, FigurePaint.glow(), Vector3(0.3 * side, 0, -1), 0.5)
		part.strand(Vector3(0.042 * side, 0.066, -0.100), Vector3(0.044 * side, 0.045, -0.092), Vector3(0.036 * side, 0.022, -0.080), 0.005, FigurePaint.tint(0.7), Vector3(0.3 * side, 0, -1), 0.5)
	part.strand(Vector3(0, 0.185, -0.092), Vector3(0, 0.15, -0.112), Vector3(0, 0.108, -0.113), 0.011, FigurePaint.tint(0.7), Vector3(0, 0, -1), 0.4)
