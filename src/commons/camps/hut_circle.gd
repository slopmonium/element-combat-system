class_name HutCircle
extends CampSite
## Round huts in a ring, all of them with the door toward the fire in their middle. Between them
## stand hurdles of willow. There is one way in, and a small one out behind.

const RING := 7.4
const HUT := 1.75
const WALL := 1.95
const ROOF := 2.7
const CLAY := Color("d8b79c")
const THATCH := Color("b08a5e")
const WILLOW := Color("8d6f55")
## Degrees of the huts, counted from the way in to the right.
const HUTS: Array[float] = [44.0, 92.0, 140.0, -44.0, -92.0, -140.0]
const HURDLES: Array[float] = [68.0, 116.0, -68.0, -116.0]
const HURDLE := 1.15


func _raise(m: Masonry) -> void:
	super(m)
	for index in HUTS.size():
		_facing_in(m, HUTS[index], RING, _hut.bind(m, index))
	for degrees in HURDLES:
		_facing_in(m, degrees, RING + 0.5, _hurdle.bind(m))
	m.up_close(func() -> void:
		for index in 5:
			var way := Vector2.from_angle(TAU * index / 5.0 + 0.7) * 2.15
			m.shape(PartMesh.new().cone(0.24, 0.27, 0.36, Timber.PALE, low(way) + Vector3.UP * 0.18))
		_playthings(m))


## Works at a place on a ring, with -Z toward the fire.
func _facing_in(m: Masonry, degrees: float, away: float, work: Callable) -> void:
	var way := Vector2(sin(deg_to_rad(degrees)), cos(deg_to_rad(degrees)))
	m.at(low(way * away), degrees, work)


func _hut(m: Masonry, number: int) -> void:
	var cloth := HearthTree.CLOTHS[number % HearthTree.CLOTHS.size()]
	m.body(PartMesh.new().cone(HUT, HUT * 1.06, WALL + 1.0, CLAY.darkened(0.05 * (number % 3)), Vector3(0, WALL / 2.0 - 0.5, 0)))
	var straw: Array[Color] = [THATCH.darkened(0.25), THATCH, THATCH.lightened(0.08), THATCH.darkened(0.1)]
	m.body(PartMesh.new().loft([[WALL - 0.32, HUT + 0.62, HUT + 0.62], [WALL + 0.5, HUT + 0.02, HUT + 0.02], [WALL + 1.6, 0.85, 0.85], [WALL + ROOF, 0.14, 0.14]], THATCH, 13, straw))
	m.shape(PartMesh.new().cone(HUT + 0.62, HUT + 0.2, 0.06, THATCH.darkened(0.45), Vector3(0, WALL - 0.33, 0)))
	m.shape(PartMesh.new().ball(0.2, WILLOW, Vector3(0, WALL + ROOF, 0), Vector3(1, 1.3, 1)))
	m.trim(Vector3(1.06, 1.68, 0.3), Color("43303a"), Vector3(0, 0.8, -HUT + 0.02))
	m.trim(Vector3(0.52, 1.5, 0.06), cloth, Vector3(0.27, 0.86, -HUT - 0.17), Vector3(0, 0, -5))
	for side: float in [-1.0, 1.0]:
		m.trim(Vector3(0.14, 1.85, 0.2), WILLOW, Vector3(side * 0.6, 0.85, -HUT - 0.08))
		m.light(Vector3(0.3, 0.34, 0.1), Color("ffd08a"), Vector3(side * 1.16, 1.15, -1.36), Vector3(0, side * -40.0, 0))
	m.trim(Vector3(1.4, 0.16, 0.24), WILLOW, Vector3(0, 1.72, -HUT - 0.08))


## Rods woven between posts, low enough to jump over.
func _hurdle(m: Masonry) -> void:
	const WIDE := 2.6
	for post in 5:
		Timber.pole(m, Vector3(-WIDE / 2.0 + WIDE * post / 4.0, -0.3, 0), Vector3(-WIDE / 2.0 + WIDE * post / 4.0, HURDLE + 0.12, 0), 0.055, WILLOW.darkened(0.2))
	for rod in 6:
		var path: PackedVector3Array = []
		var widths: PackedFloat32Array = []
		for step in 9:
			path.append(Vector3(-WIDE / 2.0 + WIDE * step / 8.0, 0.14 + rod * 0.19, 0.075 * (1 if (step / 2 + rod) % 2 else -1)))
			widths.append(0.07)
		m.shape(PartMesh.new().sweep(path, widths, WILLOW.lightened(0.05 * (rod % 3)), Vector3.BACK, 1.0, 4))
	m.bar(Vector3(WIDE, HURDLE + 1.0, 0.2), Vector3(0, HURDLE / 2.0 - 0.5, 0))


## A horse on wheels and a ball, left where somebody was called in.
func _playthings(m: Masonry) -> void:
	m.at(low(Vector2(-3.1, 2.7)), 35.0, func() -> void:
		m.shape(PartMesh.new().limb(0.11, 0.46, Timber.PALE, Vector3(0, 0.34, 0), Vector3(90, 0, 0)))
		m.shape(PartMesh.new().limb(0.065, 0.34, Timber.PALE, Vector3(0, 0.52, -0.24), Vector3(-28, 0, 0)))
		m.shape(PartMesh.new().limb(0.06, 0.24, Timber.PALE, Vector3(0, 0.65, -0.38), Vector3(68, 0, 0)))
		for side: float in [-1.0, 1.0]:
			for end: float in [-0.16, 0.16]:
				m.shape(PartMesh.new().limb(0.03, 0.26, Timber.WOOD, Vector3(side * 0.07, 0.18, end)))
				m.shape(PartMesh.new().cone(0.07, 0.07, 0.03, HearthTree.CLOTHS[0], Vector3(side * 0.11, 0.07, end), Vector3(0, 0, 90))))
	m.shape(PartMesh.new().ball(0.15, HearthTree.CLOTHS[2], low(Vector2(2.6, 3.4)) + Vector3.UP * 0.15))


func _flag_place() -> Vector2:
	return Vector2(0, -RING)
