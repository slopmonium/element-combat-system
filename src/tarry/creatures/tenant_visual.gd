class_name TenantVisual
extends CreatureVisual
## A crab that moved into something people left behind, and carries it about.

enum Shell { DRAWERS, BARREL, CHIMNEY }

const SKIN := Color("8d7088")
const SKIN_PALE := Color("c4a8b2")
const SKIN_DARK := Color("5c4a6c")
const EYE := Color("2c2440")
const LEGS := 3
const RIDE := 0.42

var _body := Node3D.new()
var _shell := Node3D.new()
var _legs: Array[Node3D] = []
var _claws: Array[Node3D] = []
var _walked := 0.0
var _fall := 0


func _build() -> void:
	add_child(_body)
	var kind: Shell = (randi() % Shell.size()) as Shell
	_piece("tenant_body", _shape_body, _body)
	_body.add_child(_shell)
	_shell.position = Vector3(0, 0.16, 0.30)
	_piece("tenant_shell_%d" % kind, _shape_shell.bind(kind), _shell)
	for side: float in [-1.0, 1.0]:
		var name_of_side := "right" if side > 0.0 else "left"
		for leg in LEGS:
			var hip := Node3D.new()
			hip.position = Vector3(side * 0.34, 0.02, -0.18 + leg * 0.24)
			_body.add_child(hip)
			_piece("tenant_leg_" + name_of_side, _shape_leg.bind(side), hip)
			_legs.append(hip)
		var claw := Node3D.new()
		claw.position = Vector3(side * 0.30, 0.04, -0.42)
		_body.add_child(claw)
		_piece("tenant_claw_" + name_of_side, _shape_claw.bind(side), claw)
		_claws.append(claw)


func _move(delta: float) -> void:
	_walked += delta * pace * 9.0
	_hear_steps()
	var back := windup * (1.0 - strike)
	var blow := strike * (1.0 - recovery)
	var ride := RIDE + 0.02 * sin(seconds * 2.0) + 0.03 * absf(sin(_walked)) * clampf(pace, 0.0, 1.0)
	var lean := Vector3.ZERO
	var tucked := 0.0
	var raised := 0.0
	var ahead := 0.0
	match action:
		&"snap":
			# The large claw goes up, waits, and comes down.
			raised = back * 1.0 - blow * 0.55
			lean = Vector3(12.0 * back - 16.0 * blow, 0, -7.0 * back)
			ahead = 0.18 * back - 0.4 * blow
		&"shove":
			# It draws its head in and throws the whole house forward.
			tucked = back * 0.8 + blow * 0.8
			ride -= 0.16 * back
			lean = Vector3(20.0 * back - 30.0 * blow, 0, 0)
			ahead = 0.35 * back - 0.45 * blow
	if helpless:
		ride *= 0.55
		lean = Vector3(0, 0, 9.0 * sin(seconds * 11.0))
		raised = 0.25 * sin(seconds * 9.0)
	if gone >= 0.0:
		# The door shuts, and nobody is home.
		tucked = smoothstep(0.0, 0.35, gone)
		ride = lerpf(RIDE, -0.02, smoothstep(0.1, 0.45, gone)) - 1.9 * smoothstep(1.9, 2.9, gone)
		lean = Vector3(0, 0, 5.0 * exp(-gone * 5.0) * sin(gone * 24.0))
	_body.position = Vector3(0, ride, ahead) + give()
	_body.rotation_degrees = _body.rotation_degrees.lerp(lean, 1.0 - exp(-18.0 * delta))
	_shell.rotation.z = 0.045 * sin(_walked + 0.6) * clampf(pace, 0.0, 1.0)
	_pose_legs(ride, tucked)
	_pose_claws(raised, tucked)


func _pose_legs(ride: float, tucked: float) -> void:
	for index in _legs.size():
		var side := -1.0 if index < LEGS else 1.0
		var phase := _walked + PI * ((index % LEGS) % 2) + (PI if side > 0.0 else 0.0)
		var swing := sin(phase) * 0.42 * clampf(pace, 0.0, 1.0)
		var lift := maxf(cos(phase), 0.0) * 0.35 * clampf(pace, 0.0, 1.0)
		var splay := ((index % LEGS) - 1.0) * -0.42
		_legs[index].rotation = Vector3(0, side * splay + swing, side * (lift + (RIDE - ride) * 0.9))
		_legs[index].scale = Vector3.ONE * lerpf(1.0, 0.05, tucked if gone >= 0.0 else 0.0)


func _pose_claws(raised: float, tucked: float) -> void:
	for index in _claws.size():
		var side := -1.0 if index == 0 else 1.0
		var share := 1.0 if side > 0.0 else 0.25
		_claws[index].rotation = Vector3(0.10 * sin(seconds * 1.6 + side) + 1.35 * raised * share, side * (-0.25 + 0.5 * maxf(raised, 0.0)), 0)
		_claws[index].scale = Vector3.ONE * lerpf(1.0, 0.05 if gone >= 0.0 else 0.6, tucked)


func _hear_steps() -> void:
	var count := int(_walked / PI)
	if count != _fall:
		_fall = count
		stepped.emit()


## Faces -Z.
func _shape_body() -> PartMesh:
	var part := PartMesh.new()
	part.ball(0.42, SKIN, Vector3(0, 0.05, 0.0), Vector3(1.0, 0.52, 1.1))
	part.ball(0.34, SKIN_PALE, Vector3(0, -0.04, -0.12), Vector3(0.95, 0.5, 1.0))
	for ridge in 4:
		part.cone(0.02, 0.07, 0.10, SKIN_DARK, Vector3(-0.18 + ridge * 0.12, 0.25 - absf(ridge - 1.5) * 0.03, -0.24), Vector3(-28, 0, 0))
	for side: float in [-1.0, 1.0]:
		var root := Vector3(side * 0.12, 0.18, -0.38)
		var top := root + Vector3(side * 0.05, 0.26, -0.05)
		part.sweep([root, root.lerp(top, 0.5) + Vector3(side * 0.03, 0, 0), top], [0.034, 0.026, 0.03], SKIN_PALE, Vector3.FORWARD, 1.0, 6)
		part.ball(0.068, EYE, top + Vector3(0, 0.04, 0))
		part.ball(0.02, Color("fff0c8"), top + Vector3(side * 0.015, 0.07, -0.058))
		part.sweep([root + Vector3(side * 0.06, -0.06, -0.02), root + Vector3(side * 0.2, 0.12, -0.24), root + Vector3(side * 0.44, 0.10, -0.42)], [0.014, 0.010, 0.004], SKIN_DARK, Vector3.UP, 1.0, 4)
	return part


## Out, up over the knee, and down to the ground.
func _shape_leg(side: float) -> PartMesh:
	var part := PartMesh.new()
	var knee := Vector3(side * 0.34, 0.20, 0)
	part.sweep([Vector3.ZERO, knee * 0.55 + Vector3(0, 0.05, 0), knee], [0.075, 0.07, 0.06], SKIN, Vector3.FORWARD, 1.0, 7)
	part.sweep([knee, knee + Vector3(side * 0.16, -0.22, 0), Vector3(side * 0.56, -RIDE - 0.02, 0)], [0.062, 0.05, 0.008], SKIN_DARK, Vector3.FORWARD, 1.0, 7)
	part.ball(0.066, SKIN_PALE, knee)
	return part


## Reaches forward. The right one is by far the larger.
func _shape_claw(side: float) -> PartMesh:
	var part := PartMesh.new()
	var size := 1.0 if side > 0.0 else 0.62
	var wrist := Vector3(side * 0.16, 0.04, -0.30) * size
	part.sweep([Vector3.ZERO, Vector3(side * 0.18, 0.02, -0.14) * size, wrist], [0.08 * size, 0.085 * size, 0.09 * size], SKIN, Vector3.UP, 1.0, 7)
	part.ball(0.21 * size, SKIN, wrist + Vector3(0, 0.02, -0.16) * size, Vector3(0.78, 0.72, 1.15))
	part.strand(wrist + Vector3(side * 0.05, 0.04, -0.30) * size, wrist + Vector3(side * 0.16, 0.10, -0.52) * size, wrist + Vector3(-side * 0.02, 0.06, -0.74) * size, 0.17 * size, SKIN_PALE, Vector3.UP, 0.7)
	part.strand(wrist + Vector3(-side * 0.08, 0.0, -0.28) * size, wrist + Vector3(-side * 0.17, 0.0, -0.46) * size, wrist + Vector3(-side * 0.06, 0.02, -0.66) * size, 0.12 * size, SKIN_DARK, Vector3.UP, 0.7)
	return part


## Its house stands on its back, a little askew.
func _shape_shell(kind: Shell) -> PartMesh:
	var part := PartMesh.new()
	match kind:
		Shell.DRAWERS:
			_shape_drawers(part)
		Shell.BARREL:
			part.merge(PartMesh.new().loft([[0.0, 0.40, 0.40], [0.12, 0.45, 0.45], [0.5, 0.52, 0.52], [0.88, 0.45, 0.45], [1.0, 0.40, 0.40], [0.96, 0.36, 0.36], [0.94, 0.01, 0.01]], FigurePaint.cloth(TarryPaint.WOOD), 14), Transform3D(Basis.from_euler(Vector3(0.42, 0, 0.10)), Vector3(0, -0.05, -0.05)))
			for hoop: float in [0.16, 0.5, 0.84]:
				var wide := 0.53 - absf(hoop - 0.5) * 0.18
				part.merge(PartMesh.new().loft([[hoop - 0.04, wide, wide], [hoop + 0.04, wide, wide]], FigurePaint.metal(TarryPaint.IRON), 14), Transform3D(Basis.from_euler(Vector3(0.42, 0, 0.10)), Vector3(0, -0.05, -0.05)))
		Shell.CHIMNEY:
			var stand := Transform3D(Basis.from_euler(Vector3(0.24, 0.3, -0.08)), Vector3(0, -0.05, 0))
			for course in 5:
				for corner in 4:
					var turn := corner * PI / 2.0 + course % 2 * 0.06
					var tone := FigurePaint.cloth(TarryPaint.STONE.lerp(TarryPaint.PALE_STONE, float((course * 3 + corner * 5) % 7) / 7.0))
					part.merge(PartMesh.new().box(Vector3(0.52, 0.20, 0.27), tone, Vector3(0.13, 0.1 + course * 0.21, 0.26)), stand * Transform3D(Basis(Vector3.UP, turn), Vector3.ZERO))
			part.merge(PartMesh.new().box(Vector3(0.94, 0.12, 0.94), FigurePaint.cloth(TarryPaint.PALE_STONE), Vector3(0, 1.10, 0)), stand)
			part.merge(PartMesh.new().cone(0.15, 0.19, 0.34, FigurePaint.cloth(TarryPaint.ACCENTS[0]), Vector3(0.12, 1.30, 0.1)), stand)
	return part


## Somebody's chest of drawers. One of them is open, and has a sock in it.
func _shape_drawers(part: PartMesh) -> void:
	var chest := PartMesh.new()
	chest.box(Vector3(1.0, 1.05, 0.62), FigurePaint.cloth(TarryPaint.WOOD), Vector3(0, 0.52, 0))
	chest.box(Vector3(1.10, 0.07, 0.72), FigurePaint.cloth(TarryPaint.BOARD), Vector3(0, 1.08, 0))
	for row in 3:
		var out := 0.22 if row == 2 else 0.0
		chest.box(Vector3(0.86, 0.27, 0.10 + out), FigurePaint.cloth(TarryPaint.BOARD.darkened(0.08)), Vector3(0, 0.20 + row * 0.33, -0.31 - out / 2.0))
		for knob: float in [-0.22, 0.22]:
			chest.ball(0.035, FigurePaint.metal(TarryPaint.BRASS), Vector3(knob, 0.20 + row * 0.33, -0.39 - out))
	chest.box(Vector3(0.16, 0.24, 0.05), FigurePaint.cloth(TarryPaint.LINNET_BLUE.darkened(0.1)), Vector3(0.26, 0.80, -0.62), Vector3(0, 0, 9))
	part.merge(chest, Transform3D(Basis.from_euler(Vector3(0.16, 0.0, 0.11)), Vector3(0, -0.04, 0.10)))
