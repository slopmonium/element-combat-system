class_name CrystalBurst
extends Node3D
## Crystals that shoot out of the ground, as wide as what they strike, and sink back into it.

const GROWING := 0.09
const STANDING := 0.42
const LASTING := 0.75
## How high they get, against how far they reach.
const HEIGHT := 0.75

static var _shape: ArrayMesh

var _crystals := MeshInstance3D.new()
var _full: Vector3
var _age := 0.0


func _init(at: Vector3, reach: float, color: Color) -> void:
	if _shape == null:
		_shape = Crystals.cluster().mesh()
	position = at
	_full = Vector3(reach, reach * HEIGHT, reach)
	_crystals.mesh = _shape
	_crystals.material_override = FigureMaterial.for_prop(color)
	_crystals.rotation.y = randf() * TAU
	add_child(_crystals)
	_show()


func _process(delta: float) -> void:
	_age += delta
	if _age >= LASTING:
		queue_free()
		return
	_show()


func _show() -> void:
	var risen := ease(minf(_age / GROWING, 1.0), 0.4) * (1.0 - smoothstep(STANDING, LASTING, _age))
	_crystals.scale = _full * Vector3(lerpf(0.6, 1.0, risen), maxf(risen, 0.01), lerpf(0.6, 1.0, risen))
