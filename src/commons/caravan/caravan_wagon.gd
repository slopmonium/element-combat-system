class_name CaravanWagon
extends AnimatableBody3D
## A wagon with a sail instead of a horse. It rolls along the ring road until a wheel breaks, or
## until nobody is left to steer it. One can stand on it and climb about on it meanwhile.

## It rolls no further.
signal halted
## The bell under its roof was heard.
signal rang

const DECK := 1.12
const LONG := 4.7
const WIDE := 1.9
const ROOF := 1.75
## Where the wheels are: to the side, and to the front and the rear.
const WHEELS := Vector2(RingRoad.TRACK / 2.0 + 0.04, RingRoad.AXLES / 2.0)
const MAST := Vector3(0, 0, -0.15)
const YARD := 5.0
const SAIL := Vector2(2.5, 1.95)
## Metres a second faster or slower, each second.
const PICKING_UP := 1.8
const BRAKING := 5.0
## How far it leans over a missing wheel, in degrees to the side and lengthwise.
const LEAN := Vector2(9.0, 5.0)
const LEANING := 0.35
## Metres between two strokes of its bell.
const CHIMES := 4.6
const CREAM := Color("dbc8a6")
const CLOTH: Array[Color] = [Color("c98d8b"), Color("7fb0b4"), Color("d9a679")]

## Where it is on the [RingRoad].
var along := 0.0
var aside := 0.0
var speed := 0.0

var _number: int
var _wheels: Array[WagonWheel] = []
var _lean := Vector2.ZERO
var _is_steered := true
var _sail: EmblemBanner
var _until_chime: float


## [param number] tells the wagons of a caravan apart. It starts at [param from] on the road.
func _init(number: int, from: float) -> void:
	_number = number
	along = from
	_stand()
	_until_chime = CHIMES * (0.3 + 0.31 * number)


func _ready() -> void:
	collision_layer = Stonework.LAYERS
	collision_mask = 0
	Stonework.show(self, "commons_wagon_%d" % _number, Stonework.once(_raise), WorldMaterial.stone(0.0))
	_make_solid(Vector3(WIDE, 0.7, LONG), Vector3(0, DECK - 0.35, 0))
	_make_solid(Vector3(WIDE, ROOF - 0.15, LONG * 0.48), Vector3(0, DECK + (ROOF - 0.15) / 2.0, LONG * 0.26))
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var wheel := WagonWheel.new()
		wheel.position = Vector3(corner.x * WHEELS.x, WagonWheel.RADIUS, corner.y * WHEELS.y)
		wheel.body.broke.connect(_on_wheel_broke.bind(corner))
		add_child(wheel)
		_wheels.append(wheel)
	_sail = EmblemBanner.new(Emblem.Id.SWIFT, SAIL, 0.5)
	_sail.position = MAST + Vector3(0, YARD - 0.12, -0.16)
	_sail.rotation.y = PI
	add_child(_sail)


func is_rolling() -> bool:
	return _is_steered and _wheels.all(func(wheel: WagonWheel) -> bool: return wheel.is_whole())


## Goes on for [param delta] seconds, and tries to be this fast. Call in every physics frame.
func roll(wanted: float, swerve: float, delta: float) -> void:
	speed = move_toward(speed, wanted if is_rolling() else 0.0, (PICKING_UP if wanted > speed and is_rolling() else BRAKING) * delta)
	if speed <= 0.0 and is_equal_approx(aside, swerve):
		return
	var metres := speed * delta
	along = fposmod(along + metres, RingRoad.LONG)
	aside = move_toward(aside, swerve, speed * 0.6 * delta)
	for wheel in _wheels:
		wheel.roll(metres)
	_stand()
	_until_chime -= metres
	if _until_chime <= 0.0:
		_until_chime = CHIMES
		rang.emit()


## Nobody is left who could steer it.
func give_up() -> void:
	if _is_steered:
		var was_rolling := is_rolling()
		_is_steered = false
		_lower_sail()
		if was_rolling:
			halted.emit()


## Somebody put its wheels on again while nobody looked.
func mend() -> void:
	for wheel in _wheels:
		wheel.mend()
	_lean = Vector2.ZERO
	_stand()


func _on_wheel_broke(corner: Vector2) -> void:
	if _lean.is_zero_approx():
		var tween := create_tween().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT).set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		tween.tween_method(func(share: float) -> void:
			_lean = corner * share
			_stand(), 0.0, 1.0, LEANING)
		if _is_steered:
			halted.emit()


func _stand() -> void:
	var leaning := Basis.from_euler(Vector3(deg_to_rad(_lean.y * LEAN.y), 0, deg_to_rad(-_lean.x * LEAN.x)))
	var down := Vector3.DOWN * 0.18 * _lean.length()
	transform = RingRoad.place(along, aside) * Transform3D(leaning, down)


func _lower_sail() -> void:
	var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(_sail, "scale:y", 0.12, 1.1)


func _make_solid(size: Vector3, at: Vector3) -> void:
	var collider := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	collider.shape = box
	collider.position = at
	add_child(collider)


## Its front is at -Z, where somebody can stand.
func _raise(m: Masonry) -> void:
	m.trim(Vector3(WIDE, 0.12, LONG), Timber.PALE, Vector3(0, DECK - 0.06, 0))
	for beam: float in [-0.55, 0.55]:
		m.trim(Vector3(0.16, 0.22, LONG + 0.3), Timber.WOOD, Vector3(beam, DECK - 0.23, 0))
	for axle: float in [-1.0, 1.0]:
		Timber.pole(m, Vector3(-WHEELS.x, WagonWheel.RADIUS, axle * WHEELS.y), Vector3(WHEELS.x, WagonWheel.RADIUS, axle * WHEELS.y), 0.08)
		m.trim(Vector3(0.9, 0.3, 0.22), Timber.WOOD, Vector3(0, DECK - 0.42, axle * WHEELS.y))
	for side: float in [-1.0, 1.0]:
		m.trim(Vector3(0.07, 0.3, LONG), Timber.WOOD, Vector3(side * WIDE / 2.0, DECK + 0.02, 0))
		m.trim(Vector3(0.09, 0.09, LONG * 0.5), CLOTH[_number % 3].darkened(0.25), Vector3(side * WIDE / 2.0, DECK + 0.2, -LONG * 0.25))
	_mast(m)
	_roof(m)
	m.up_close(_belongings.bind(m))


func _mast(m: Masonry) -> void:
	Timber.pole(m, MAST + Vector3.UP * (DECK - 0.3), MAST + Vector3.UP * (YARD + 0.75), 0.1)
	Timber.pole(m, MAST + Vector3(-SAIL.x * 0.56, YARD, -0.12), MAST + Vector3(SAIL.x * 0.56, YARD, -0.12), 0.06)
	for side: float in [-1.0, 1.0]:
		_rope(m, MAST + Vector3(side * SAIL.x * 0.54, YARD, -0.12), Vector3(side * WIDE * 0.48, DECK + 0.1, 0.0), 0.12)
		_rope(m, MAST + Vector3(0, YARD + 0.7, 0), Vector3(side * WIDE * 0.42, DECK + 0.1, -LONG * 0.48), 0.05)
	m.shape(PartMesh.new().cone(0.0, 0.11, 0.4, Timber.PALE, MAST + Vector3.UP * (YARD + 0.95)))


static func _rope(m: Masonry, from: Vector3, to: Vector3, sag: float) -> void:
	m.shape(PartMesh.new().sweep([from, from.lerp(to, 0.5) + Vector3.DOWN * sag, to], [0.018, 0.018, 0.018], Color("d8c3a0"), Vector3.BACK, 1.0, 3))


## Striped cloth over hoops, with a door of cloth at the rear.
func _roof(m: Masonry) -> void:
	const HOOPS := 6
	var tone := CLOTH[_number % CLOTH.size()]
	var front := LONG * 0.02
	var rear := LONG * 0.5
	var arch := func(share: float, bulge: float) -> Vector3:
		var angle := PI * share
		return Vector3(-cos(angle) * (WIDE / 2.0 + bulge), DECK + 0.15 + pow(sin(angle), 0.62) * (ROOF - 0.15 + bulge), 0)
	for piece in HOOPS:
		var from := lerpf(front, rear, float(piece) / HOOPS)
		var to := lerpf(front, rear, float(piece + 1) / HOOPS)
		var part := PartMesh.new()
		const STEPS := 12
		for step in STEPS + 1:
			for end in 3:
				var at: Vector3 = arch.call(float(step) / STEPS, -0.05 if end == 1 else 0.0)
				at.z = lerpf(from, to, end / 2.0)
				part.vertices.append(at)
				part.normals.append(Vector3(at.x, (at.y - DECK) * 0.8, 0).normalized())
				part.colors.append(tone if piece % 2 else tone.lerp(CREAM, 0.8))
		for step in STEPS:
			for end in 2:
				var corner := step * 3 + end
				part.indices.append_array([corner, corner + 3, corner + 1, corner + 1, corner + 3, corner + 4])
		m.shape(part)
	for end: float in [front, rear]:
		var path: PackedVector3Array = []
		var widths: PackedFloat32Array = []
		for step in 13:
			var at: Vector3 = arch.call(step / 12.0, 0.02)
			path.append(at + Vector3.BACK * end)
			widths.append(0.045)
		m.shape(PartMesh.new().sweep(path, widths, Timber.WOOD, Vector3.BACK, 1.0, 4))
		# It is dark inside, behind a cloth that is pushed aside.
		var wall := PartMesh.new()
		wall.vertices.append(Vector3(0, DECK, end))
		for step in 13:
			var at: Vector3 = arch.call(step / 12.0, -0.03)
			wall.vertices.append(at + Vector3.BACK * end)
		var outward := Vector3.FORWARD if end == front else Vector3.BACK
		for index in wall.vertices.size():
			wall.normals.append(outward)
			wall.colors.append(Color("5a4655"))
		for step in 12:
			wall.indices.append_array([0, step + 1, step + 2] if end == rear else [0, step + 2, step + 1])
		m.shape(wall)
		for side: float in [-1.0, 1.0]:
			m.trim(Vector3(0.42, ROOF * 0.78, 0.05), tone.darkened(0.08), Vector3(side * 0.6, DECK + ROOF * 0.42, end + outward.z * 0.05), Vector3(0, 0, side * 5.0))


## What they carry: baskets, pots, a rolled carpet, a lantern and the bell.
func _belongings(m: Masonry) -> void:
	var tone := CLOTH[(_number + 1) % CLOTH.size()]
	for side: float in [-1.0, 1.0]:
		for thing in 3:
			var at := Vector3(side * (WIDE / 2.0 + 0.13), DECK - 0.05 - 0.04 * thing, 0.45 + thing * 0.62)
			match (thing + _number + int(side > 0.0)) % 3:
				0:
					m.shape(PartMesh.new().cone(0.19, 0.14, 0.32, Color("b08a5e"), at))
					m.shape(PartMesh.new().ball(0.16, Color("6f9a58"), at + Vector3.UP * 0.18, Vector3(1, 0.7, 1)))
				1:
					m.shape(PartMesh.new().loft([[-0.2, 0.08, 0.08], [-0.08, 0.17, 0.17], [0.08, 0.14, 0.14], [0.16, 0.07, 0.07], [0.2, 0.1, 0.1]], Color("c07a5a"), 9), Transform3D(Basis.IDENTITY, at))
				2:
					m.shape(PartMesh.new().cone(0.13, 0.13, 0.05, Timber.IRON, at, Vector3(0, 0, 90)))
	m.shape(PartMesh.new().limb(0.14, 1.7, tone, Vector3(0, DECK + 0.14, -LONG * 0.43), Vector3(0, 0, 90)))
	var lamp := Vector3(0.62, DECK + ROOF * 0.8, 0.0)
	m.shape(PartMesh.new().cone(0.03, 0.13, 0.1, Timber.IRON, lamp + Vector3.UP * 0.16))
	m.light(Vector3(0.14, 0.2, 0.14), Color("ffd694"), lamp)
	m.shape(PartMesh.new().loft([[-0.16, 0.13, 0.13], [-0.1, 0.1, 0.1], [0.04, 0.07, 0.07], [0.08, 0.02, 0.02]], RoyalStone.GOLD, 10), Transform3D(Basis.IDENTITY, Vector3(-0.62, DECK + ROOF * 0.8, -0.02)))
