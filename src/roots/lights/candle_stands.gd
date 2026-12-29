class_name CandleStands
extends LightStands
## What gives light in the Archive: candles on brackets, on tall stands and on rings that hang from the
## ceiling, and the writing on its walls.

const BRASS := Color("b08d57")
const BRACKET_HIGH := 2.7
const STAND_HIGH := 2.1
const RING_HIGH := 5.4
const RING_WIDE := 1.15
const SCRIPT_HIGH := 3.9

static var _shapes: Dictionary[StringName, ArrayMesh] = {}


func torch() -> Node3D:
	var feet: Array[Vector3] = [Vector3(-0.3, BRACKET_HIGH, 0.5), Vector3(0, BRACKET_HIGH + 0.08, 0.58), Vector3(0.3, BRACKET_HIGH, 0.5)]
	return _burning(&"bracket", feet, 0.32, func(m: Masonry) -> void:
		m.trim(Vector3(0.3, 0.6, 0.1), BRASS.darkened(0.3), Vector3(0, BRACKET_HIGH - 0.35, 0.05))
		m.trim(Vector3(0.09, 0.09, 0.62), BRASS, Vector3(0, BRACKET_HIGH - 0.25, 0.3), Vector3(-24, 0, 0))
		m.trim(Vector3(0.95, 0.07, 0.3), BRASS, Vector3(0, BRACKET_HIGH - 0.03, 0.53)), Vector3(0, BRACKET_HIGH + 0.7, 0.9), 11.0, 12.5)


func bowl() -> Node3D:
	var feet: Array[Vector3] = [Vector3.UP * (STAND_HIGH + 0.25)]
	for arm in 5:
		feet.append(Vector3(0.62, STAND_HIGH, 0).rotated(Vector3.UP, TAU * arm / 5.0))
	return _burning(&"stand", feet, 0.34, func(m: Masonry) -> void:
		m.shape(PartMesh.new().cone(0.3, 0.6, 0.2, BRASS.darkened(0.25), Vector3.UP * 0.1).cone(0.07, 0.11, STAND_HIGH, BRASS, Vector3.UP * STAND_HIGH / 2.0).ball(0.17, BRASS.lightened(0.1), Vector3.UP * 1.1))
		for arm in 5:
			m.at(Vector3.ZERO, 72.0 * arm, func() -> void:
				m.trim(Vector3(0.62, 0.07, 0.07), BRASS, Vector3(0.31, STAND_HIGH - 0.12, 0), Vector3(0, 0, 10))
				m.shape(PartMesh.new().cone(0.15, 0.08, 0.07, BRASS, Vector3(0.62, STAND_HIGH - 0.03, 0)))), Vector3.UP * (STAND_HIGH + 1.0), 16.0, 15.0)


func lantern(high: float) -> Node3D:
	var feet: Array[Vector3] = []
	for arm in 8:
		feet.append(Vector3(RING_WIDE, RING_HIGH, 0).rotated(Vector3.UP, TAU * arm / 8.0))
	return _burning(&"ring_%.1f" % high, feet, 0.3, func(m: Masonry) -> void:
		for arm in 8:
			m.at(Vector3.ZERO, 45.0 * arm, func() -> void:
				m.trim(Vector3(0.1, 0.12, 0.95), BRASS, Vector3(RING_WIDE * 0.93, RING_HIGH - 0.06, 0.0)))
		for chain in 4:
			var way := Vector3(RING_WIDE * 0.93, 0, 0).rotated(Vector3.UP, TAU * chain / 4.0)
			m.shape(PartMesh.new().sweep([way + Vector3.UP * RING_HIGH, Vector3.UP * (RING_HIGH + 1.7)], [0.035, 0.035], BRASS.darkened(0.3), Vector3.UP, 1.0, 4))
		m.trim(Vector3(0.07, high - RING_HIGH - 1.6, 0.07), BRASS.darkened(0.3), Vector3.UP * (high + RING_HIGH + 1.6) / 2.0), Vector3.UP * (RING_HIGH - 0.4), 16.0, 14.0)


## Nobody would light one among so much paper.
func oven() -> Node3D:
	return bowl()


func writing() -> Node3D:
	var result := Node3D.new()
	var look := ScriptLook.new()
	look.position = Vector3(0, SCRIPT_HIGH, 0.14)
	result.add_child(look)
	return result


## [param feet] is where the candles stand, each about [param tall] metres high.
static func _burning(title: StringName, feet: Array[Vector3], tall: float, build: Callable, lit_from: Vector3, reach: float, strength: float) -> Node3D:
	var wicks: Array[Vector3] = []
	for index in feet.size():
		wicks.append(feet[index] + Vector3.UP * tall * (0.75 + 0.25 * ((index * 2) % 3)))
	if title not in _shapes:
		var m := Masonry.new()
		build.call(m)
		for index in feet.size():
			var high := wicks[index].y - feet[index].y
			m.shape(PartMesh.new().cone(0.055, 0.07, high, Candle.WAX, feet[index] + Vector3.UP * high / 2.0))
		_shapes[title] = m.part.mesh()
	var stand := RoomDevice.seen(_shapes[title], WorldMaterial.stone(0.0))
	stand.add_child(CandleLook.new(wicks, lit_from, reach, LampStrength.of(strength)))
	return stand
