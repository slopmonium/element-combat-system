class_name Clod
## A lump of ground, torn out whole: flat on top, ragged below.

const AROUND := 14


## [param size] is how wide it is, and [param deep] how far it hangs down.
static func raise(m: Masonry, size: Vector2, deep: float, seed: int, turf := true) -> void:
	var noise := FastNoiseLite.new()
	noise.seed = seed
	noise.frequency = 0.5
	var rows: Array[Vector3] = [ # share of the width, share of the depth, roughness
		Vector3(0.0, 0.0, 0.0), Vector3(0.82, 0.0, 0.02), Vector3(1.0, -0.03, 0.10), Vector3(0.97, -0.16, 0.16), Vector3(0.72, -0.42, 0.24), Vector3(0.40, -0.74, 0.24), Vector3(0.0, -1.0, 0.0),
	]
	var part := PartMesh.new()
	for row in rows.size():
		for step in AROUND:
			var way := Vector2.from_angle(TAU * step / AROUND)
			var rough := 1.0 + noise.get_noise_3d(way.x * 2.0, row * 1.3, way.y * 2.0) * rows[row].z * 4.0
			var at := way * size * 0.5 * rows[row].x * rough
			var low := rows[row].y * deep * (1.0 + noise.get_noise_2d(at.x + row, at.y) * (0.5 if row > 2 else 0.0))
			part.vertices.append(Vector3(at.x, low, at.y))
			part.normals.append(Vector3.UP)
			part.colors.append(_tone(row, turf))
	for row in rows.size() - 1:
		for step in AROUND:
			var next := (step + 1) % AROUND
			var a := row * AROUND + step
			var b := row * AROUND + next
			part.indices.append_array([a, a + AROUND, b, b, a + AROUND, b + AROUND])
	var cut := part.faceted()
	m.shape(cut)
	m.solid(cut)


static func _tone(row: int, turf: bool) -> Color:
	if row < 3:
		return TarryPaint.TURF if turf else TarryPaint.STONE
	return TarryPaint.SOIL[row - 3]
