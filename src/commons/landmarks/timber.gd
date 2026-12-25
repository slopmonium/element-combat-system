class_name Timber
## Things made of wood, for camps and what lies about in the lands.

const WOOD := Color("6d5150")
const PALE := Color("93715f")
const IRON := Color("4d4654")


static func pole(m: Masonry, from: Vector3, to: Vector3, thick: float, tone := WOOD) -> void:
	var outward := Vector3.BACK if absf((to - from).normalized().z) < 0.7 else Vector3.RIGHT
	m.shape(PartMesh.new().sweep([from, to], [thick, thick * 0.85], tone, outward, 1.0, 5))


## Seen and solid. [param at] is the middle of its bottom.
static func crate(m: Masonry, size: Vector3, at: Vector3, degrees := 0.0) -> void:
	m.at(at, degrees, func() -> void:
		m.block(size, PALE, Vector3.UP * size.y / 2.0)
		for side: float in [-1.0, 1.0]:
			for high: float in [0.08, 0.92]:
				m.trim(Vector3(size.x + 0.08, 0.13, 0.05), WOOD, Vector3(0, size.y * high, side * size.z / 2.0))
				m.trim(Vector3(0.05, 0.13, size.z + 0.08), WOOD, Vector3(side * size.x / 2.0, size.y * high, 0))
			m.trim(Vector3(0.13, size.y, 0.06), WOOD, Vector3(side * size.x * 0.42, size.y / 2.0, size.z / 2.0 + 0.01)))


## Upright, turning about its Z axis.
static func wheel(m: Masonry, radius: float, moved: Transform3D) -> void:
	const RIM := 12
	m.within(moved, func() -> void:
		var path: PackedVector3Array = []
		var widths: PackedFloat32Array = []
		for step in RIM + 1:
			path.append(Vector3(cos(TAU * step / RIM), sin(TAU * step / RIM), 0) * radius)
			widths.append(0.07)
		m.shape(PartMesh.new().sweep(path, widths, WOOD, Vector3.BACK, 1.0, 5))
		for spoke in 3:
			var way := Vector3.RIGHT.rotated(Vector3.BACK, PI * spoke / 3.0) * radius
			pole(m, -way, way, 0.045, PALE)
		m.shape(PartMesh.new().cone(0.14, 0.14, 0.26, IRON, Vector3.ZERO, Vector3(90, 0, 0))))


## A plank between two feet, to sit on.
static func bench(m: Masonry, moved: Transform3D, wide := 2.0) -> void:
	m.within(moved, func() -> void:
		m.block(Vector3(wide, 0.09, 0.42), PALE, Vector3(0, 0.5, 0))
		for side: float in [-1.0, 1.0]:
			m.trim(Vector3(0.09, 0.48, 0.36), WOOD, Vector3(side * wide * 0.38, 0.24, 0)))


## A chest that somebody left open. [param inside] is the colour of what is in it.
static func chest(m: Masonry, at: Vector3, degrees: float, inside := Color("33262f")) -> void:
	m.at(at, degrees, func() -> void:
		m.block(Vector3(1.1, 0.55, 0.7), WOOD, Vector3(0, 0.27, 0))
		m.trim(Vector3(0.98, 0.04, 0.58), inside, Vector3(0, 0.545, 0))
		m.trim(Vector3(1.1, 0.62, 0.12), WOOD, Vector3(0, 0.82, -0.42), Vector3(-18, 0, 0))
		for side: float in [-1.0, 1.0]:
			m.trim(Vector3(0.09, 0.57, 0.74), IRON, Vector3(side * 0.36, 0.27, 0)))
