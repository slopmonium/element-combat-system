class_name GrassTuft
## Five curved blades. Red holds the height along a blade, for grass.gdshader.

const BLADES := 5


## [param bends] is how many pieces a blade is made of. One makes it straight.
static func build(chance: RandomNumberGenerator, bends := 2) -> ArrayMesh:
	var part := PartMesh.new()
	for blade in BLADES:
		var angle := TAU * blade / BLADES + chance.randf_range(-0.4, 0.4)
		var out := Vector3(cos(angle), 0, sin(angle))
		var side := out.cross(Vector3.UP) * chance.randf_range(0.022, 0.036)
		var tall := chance.randf_range(0.26, 0.52)
		var foot := out * chance.randf_range(0.02, 0.14)
		var lean := chance.randf_range(0.08, 0.24)
		var first := part.vertices.size()
		for step in bends + 1:
			var along := float(step) / bends
			var at := foot + out * lean * along * along + Vector3.UP * tall * along
			for edge: float in ([-1.0, 1.0] if step < bends else [0.0]):
				part.vertices.append(at + side * edge * (1.0 - along * 0.35))
				part.normals.append(Vector3.UP)
				part.colors.append(Color(along, 0, 0))
		for step in bends - 1:
			var low := first + step * 2
			part.indices.append_array([low, low + 1, low + 2, low + 1, low + 3, low + 2])
		var top := first + (bends - 1) * 2
		part.indices.append_array([top, top + 1, top + 2])
	return part.mesh()


## The same from far away: straight blades, a little wider so that they do not flicker.
static func build_simple(chance: RandomNumberGenerator) -> ArrayMesh:
	var part := PartMesh.new()
	for blade in BLADES:
		var out := Vector3.RIGHT.rotated(Vector3.UP, TAU * blade / BLADES + chance.randf_range(-0.4, 0.4))
		var side := out.cross(Vector3.UP) * chance.randf_range(0.03, 0.045)
		var foot := out * chance.randf_range(0.02, 0.14)
		var first := part.vertices.size()
		for corner: Vector3 in [foot - side, foot + side, foot + out * chance.randf_range(0.08, 0.24) + Vector3.UP * chance.randf_range(0.26, 0.52)]:
			part.vertices.append(corner)
			part.normals.append(Vector3.UP)
			part.colors.append(Color(0.0 if part.vertices.size() < first + 3 else 1.0, 0, 0))
		part.indices.append_array([first, first + 1, first + 2])
	return part.mesh()
