class_name LittleGround
## The ground that the little town stands on: a round piece of the valley, as it was before
## anything fell on it. Built at full size.

const MIDDLE := Vector2(0, -4)
const RADIUS := 104.0
## Toward its edge it evens out to this height.
const EDGE := 9.0
const RINGS := 40
const AROUND := 84
const BOTTOM := -9.0


static func turf() -> ArrayMesh:
	var part := PartMesh.new()
	for ring in RINGS + 1:
		for step in AROUND:
			var at := _place(ring, step)
			part.vertices.append(Vector3(at.x, _height(at), at.y))
			var east := _height(at + Vector2(1.0, 0)) - _height(at - Vector2(1.0, 0))
			var south := _height(at + Vector2(0, 1.0)) - _height(at - Vector2(0, 1.0))
			part.normals.append(Vector3(-east, 2.0, -south).normalized())
			part.colors.append(Color.WHITE)
	_weave(part, RINGS)
	return part.mesh()


## The side, where it was cut out.
static func rim() -> ArrayMesh:
	var part := PartMesh.new()
	const LAYERS := 4
	for layer in LAYERS + 1:
		for step in AROUND:
			var at := _place(RINGS, step)
			var out := (at - MIDDLE).normalized()
			at -= out * layer * 1.6
			var high := lerpf(_height(_place(RINGS, step)), BOTTOM, float(layer) / LAYERS)
			part.vertices.append(Vector3(at.x, high, at.y))
			part.normals.append(Vector3(out.x, -0.2, out.y).normalized())
			part.colors.append(TarryPaint.SOIL[mini(layer, 3)])
	_weave(part, LAYERS)
	return part.mesh()


## Where the square's paving has a hole today.
static func paving() -> ArrayMesh:
	var wide := TownPlan.PIT_RADIUS + 1.0
	return PartMesh.new().loft([[0.03, wide, wide], [0.03, 0.01, 0.01]], Color.WHITE, 28).mesh()


static func _height(at: Vector2) -> float:
	return lerpf(TarryLand.height(at), EDGE, smoothstep(0.80, 0.97, at.distance_to(MIDDLE) / RADIUS))


static func _place(ring: int, step: int) -> Vector2:
	return MIDDLE + Vector2.from_angle(TAU * step / AROUND) * RADIUS * ring / RINGS


static func _weave(part: PartMesh, rings: int) -> void:
	for ring in rings:
		for step in AROUND:
			var a := ring * AROUND + step
			var b := ring * AROUND + (step + 1) % AROUND
			part.indices.append_array([a, a + AROUND, b, b, a + AROUND, b + AROUND])
