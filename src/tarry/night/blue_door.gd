class_name BlueDoor
extends Node3D
## A door with a painted bird on it. It stands where somebody put it, and leads nowhere until
## it is opened.

signal opened

const WIDE := 1.16
const HIGH := 2.2
const OPEN := 88.0

var _leaf := AnimatableBody3D.new()


func _ready() -> void:
	add_child(Structure.fixed("tarry_blue_frame", _frame, TarryMaterial.built()))
	_leaf.sync_to_physics = false
	Structure.fill(_leaf, "tarry_blue_leaf", _build_leaf, TarryMaterial.built())
	_leaf.position = Vector3(-WIDE / 2.0, 0, 0)
	add_child(_leaf)


## Swings inward, slowly.
func open() -> void:
	opened.emit()
	create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).tween_property(_leaf, ^"rotation_degrees:y", OPEN, 3.4)


func _frame(m: Masonry) -> void:
	for side: float in [-1.0, 1.0]:
		m.block(Vector3(0.2, HIGH + 0.25, 0.26), TarryPaint.PALE_STONE.lightened(0.2), Vector3(side * (WIDE / 2.0 + 0.1), HIGH / 2.0 + 0.1, 0))
	m.block(Vector3(WIDE + 0.5, 0.24, 0.3), TarryPaint.PALE_STONE.lightened(0.2), Vector3(0, HIGH + 0.14, 0))
	m.trim(Vector3(0.26, 0.5, 0.18), TarryPaint.PALE_STONE.lightened(0.2), Vector3(0, HIGH + 0.45, 0))
	m.trim(Vector3(WIDE + 0.2, 0.06, 0.6), TarryPaint.BOARD, Vector3(0, 0.02, 0.1))


## Seen from the front its hinges are on the left.
func _build_leaf(m: Masonry) -> void:
	var blue := TarryPaint.LINNET_BLUE
	m.block(Vector3(WIDE, HIGH, 0.08), blue, Vector3(WIDE / 2.0, HIGH / 2.0, 0))
	for level: float in [0.52, 1.56]:
		m.trim(Vector3(WIDE - 0.3, 0.86, 0.1), blue.darkened(0.13), Vector3(WIDE / 2.0, level, 0))
	m.trim(Vector3(0.09, 0.09, 0.22), TarryPaint.BRASS, Vector3(WIDE - 0.12, 1.06, 0))
	_bird(m, Vector3(WIDE / 2.0, 1.58, 0.058))


## A linnet, painted by someone who had seen many.
func _bird(m: Masonry, at: Vector3) -> void:
	var bird := PartMesh.new()
	var flat := Vector3(90, 0, 0)
	bird.cone(0.2, 0.2, 0.012, Color("ead9c6"), Vector3(0, 0, 0), flat, Vector3(1.0, 1.0, 0.72))
	bird.cone(0.11, 0.11, 0.014, Color("d8a08c"), Vector3(0.13, -0.02, 0.003), flat, Vector3(1.0, 1.0, 0.8))
	bird.cone(0.1, 0.1, 0.016, Color("ead9c6"), Vector3(0.17, 0.14, 0.003), flat)
	bird.cone(0.05, 0.05, 0.018, Color("c96a6a"), Vector3(0.19, 0.2, 0.004), flat)
	bird.cone(0.014, 0.014, 0.02, Color("2a2440"), Vector3(0.2, 0.15, 0.006), flat)
	bird.box(Vector3(0.08, 0.03, 0.014), Color("e0b070"), Vector3(0.29, 0.13, 0.003), Vector3(0, 0, -8))
	bird.box(Vector3(0.3, 0.12, 0.016), Color("8a6a62"), Vector3(-0.07, 0.03, 0.005), Vector3(0, 0, 20))
	bird.box(Vector3(0.24, 0.07, 0.014), Color("6f5458"), Vector3(-0.27, -0.06, 0.003), Vector3(0, 0, 24))
	bird.box(Vector3(0.02, 0.12, 0.012), Color("6f5458"), Vector3(0.02, -0.2, 0.002))
	bird.box(Vector3(0.44, 0.025, 0.012), Color("8a6a62"), Vector3(0.02, -0.26, 0.002), Vector3(0, 0, 3))
	m.shape(bird, Transform3D(Basis.IDENTITY, at))
