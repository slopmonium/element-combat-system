class_name EyeLid
extends StaticBody3D
## The lid of the closed eye. It turns up about the middle of the eye, slowly, and falls shut
## fast. On its inside is a painting.

## It begins to go up or down.
signal stirred(opens: bool)

const RAISED := deg_to_rad(63.0)
const SECONDS_UP := 1.6
const SECONDS_DOWN := 0.4
## From here on one can go beneath it.
const PASSABLE := 0.7
## How far its two sides are from the middle of the eye.
const OUTSIDE := 7.12
const PAINTED := 6.62
## How far it reaches beyond the edges of the opening, and how high above its lower edge a line
## is drawn along it.
const OVERLAP := 0.75
const LINE := 0.34
const COLUMNS := 36
const ROWS := 10

var is_open := false

## 0 is shut, 1 is up.
var _raised := 0.0
var _turning := Node3D.new()


func _ready() -> void:
	Stonework.fill(self, "commons_eye_lid", Stonework.once(_raise), WorldMaterial.stone(0.15))
	for child in get_children(): # what stops people stays where the lid is when it is shut
		if child is MeshInstance3D:
			child.reparent(_turning, false)
	add_child(_turning)


func turn(open: bool) -> void:
	if open != is_open:
		is_open = open
		stirred.emit(open)


func _process(delta: float) -> void:
	var before := _raised
	_raised = move_toward(_raised, 1.0 if is_open else 0.0, delta / (SECONDS_UP if is_open else SECONDS_DOWN))
	if _raised == before:
		return
	_turning.rotation.x = RAISED * smoothstep(0.0, 1.0, _raised)
	_let_pass(is_open and _raised > PASSABLE)


func _let_pass(free: bool) -> void:
	for child in get_children():
		if child is CollisionShape3D:
			(child as CollisionShape3D).disabled = free


## Its middle is that of the eye, which looks toward -Z.
func _raise(m: Masonry) -> void:
	m.body(_shell())
	m.shape(LidPainting.paint(Vector3.ZERO, PAINTED))
	var line: PackedVector3Array = []
	var widths: PackedFloat32Array = []
	for step in 25:
		var x := lerpf(-1.0, 1.0, step / 24.0) * ClosedEye.CORNER.x
		line.append(_toward(x, ClosedEye.edge(ClosedEye.LOW, x) + LINE) * OUTSIDE)
		widths.append(0.05 + 0.13 * cos(x / ClosedEye.CORNER.x * PI / 2.0))
	m.shape(PartMesh.new().sweep(line, widths, ClosedEye.KOHL, Vector3.FORWARD, 0.4, 6))


## A piece of a hollow ball that covers the opening and a little more.
func _shell() -> PartMesh:
	var part := PartMesh.new()
	var widest := ClosedEye.CORNER.x + OVERLAP
	for side: float in [OUTSIDE, PAINTED]:
		for column in COLUMNS + 1:
			var x := sin(lerpf(-1.0, 1.0, float(column) / COLUMNS) * PI / 2.0) * widest
			var narrow := x * ClosedEye.CORNER.x / widest
			for row in ROWS + 1:
				var share := lerpf(-1.0, 1.0, float(row) / ROWS)
				var low := ClosedEye.edge(ClosedEye.LOW, narrow)
				var high := ClosedEye.edge(ClosedEye.HIGH, narrow)
				var way := _toward(x, lerpf(low, high, share * 0.5 + 0.5) + share * OVERLAP * sqrt(1.0 - pow(x / widest, 2.0)))
				part.vertices.append(way * side)
				part.normals.append(way if side == OUTSIDE else -way)
				part.colors.append(ClosedEye.SKIN if side == OUTSIDE else LidPainting.NIGHT)
	var each := ROWS + 1
	var inner := each * (COLUMNS + 1)
	for column in COLUMNS:
		for row in ROWS:
			var at := column * each + row
			part.indices.append_array([at, at + each, at + 1, at + each, at + each + 1, at + 1])
			part.indices.append_array([inner + at, inner + at + 1, inner + at + each, inner + at + each, inner + at + 1, inner + at + each + 1])
		for rim: int in [column * each, column * each + ROWS]:
			var ring: Array[int] = [rim, rim + each, inner + rim + each, rim, inner + rim + each, inner + rim]
			if rim % each == 0:
				ring.reverse()
			part.indices.append_array(ring)
	return part


## The direction in which something lies that is seen there from in front.
static func _toward(x: float, y: float) -> Vector3:
	return (ClosedEye.on_lid(x, y) - ClosedEye.MIDDLE).normalized()
