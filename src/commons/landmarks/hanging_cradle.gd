class_name HangingCradle
extends Node3D
## A cradle that hangs on two ropes and never quite comes to rest.

const LONG := 3.95
const SWING := deg_to_rad(6.0)
const PACE := 1.15
const REACH := 40.0

var _time := 0.0


func _ready() -> void:
	Stonework.show(self, "hanging_cradle", Stonework.once(_build), WorldMaterial.bark())
	for part: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
		part.visibility_range_end = REACH


func _process(delta: float) -> void:
	_time = fmod(_time + delta * PACE, TAU)
	rotation.x = sin(_time) * SWING


## Hung up at 0.
func _build(m: Masonry) -> void:
	for side: float in [-1.0, 1.0]:
		m.shape(PartMesh.new().sweep([Vector3(side * 0.12, 0, 0), Vector3(side * 0.55, -LONG + 0.5, 0)], [0.022, 0.022], HearthTree.CLOTHS[1], Vector3.BACK, 1.0, 4))
		m.trim(Vector3(0.06, 0.42, 0.52), Timber.PALE, Vector3(side * 0.55, -LONG + 0.24, 0))
	m.shape(PartMesh.new().shell([[-LONG + 0.40, 0.56, 0.34], [-LONG + 0.18, 0.55, 0.29], [-LONG, 0.52, 0.14]], 0.0, 360.0, Timber.PALE, Timber.WOOD, 14))
	m.shape(PartMesh.new().ball(0.3, HearthTree.CLOTHS[0], Vector3(0.08, -LONG + 0.20, 0), Vector3(1.45, 0.5, 0.85)))
	m.shape(PartMesh.new().ball(0.14, HearthTree.CLOTHS[1], Vector3(-0.36, -LONG + 0.28, 0), Vector3(0.9, 0.6, 1.3)))
