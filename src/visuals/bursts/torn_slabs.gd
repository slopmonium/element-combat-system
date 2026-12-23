class_name TornSlabs
extends Node3D
## Pieces of ground that a blow throws up around it. They stand askew for a moment and sink.

const COUNT := 10
## Nothing rises within this angle toward +Z, so that whoever dealt the blow stays in sight.
const GAP := 2.0
const STONE := Color("d6c2b2")
const RISING := 0.09
const STANDING := 1.05
const SINKING := 0.35

static var _shape: ArrayMesh
static var _paint: ShaderMaterial

var _slabs: Array[MeshInstance3D] = []
var _rests: Array[Transform3D] = []


## Call in the tree.
func lay_out(middle: Transform3D, radius: float) -> void:
	if _shape == null:
		_shape = _slab_mesh()
		_paint = FigureMaterial.for_prop()
	var chance := RandomNumberGenerator.new()
	chance.seed = 3
	for index in COUNT:
		var angle := GAP / 2.0 + (index + chance.randf_range(0.2, 0.8)) * (TAU - GAP) / COUNT
		var outward := middle.basis * Vector3(sin(angle), 0.0, cos(angle))
		var spot := middle.origin + outward * radius * chance.randf_range(0.7, 1.35)
		if not Ground.is_under(self, spot, 1.5, 3.0):
			continue
		var tilt := Basis(outward.cross(Vector3.UP).normalized(), -chance.randf_range(0.5, 1.0)) * Basis(Vector3.UP, atan2(outward.x, outward.z))
		var size := chance.randf_range(0.6, 1.25)
		var slab := MeshInstance3D.new()
		slab.mesh = _shape
		slab.material_override = _paint
		slab.visible = false
		slab.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(slab)
		_slabs.append(slab)
		_rests.append(Transform3D(tilt.scaled(Vector3.ONE * size), Ground.under(self, spot, 1.5, 3.0)))


## [param since] are the seconds since the blow.
func show_moment(since: float) -> void:
	var up := ShowPiece.share(since, 0.0, RISING)
	var down := ShowPiece.share(since, STANDING, STANDING + SINKING)
	for index in _slabs.size():
		_slabs[index].visible = since > 0.0 and down < 1.0
		var hop := sin(minf(since / 0.24, 1.0) * PI) * 0.35 * float(index % 3)
		_slabs[index].global_transform = _rests[index].translated(Vector3.UP * (up - 1.0 - down * down * 1.4 + hop))


static func _slab_mesh() -> ArrayMesh:
	var part := PartMesh.new()
	var paint := FigurePaint.cloth(STONE)
	part.wedge(Vector3(1.0, 1.2, 0.34), paint, Vector3(0.05, 0.35, 0))
	part.box(Vector3(0.7, 0.5, 0.3), FigurePaint.cloth(STONE.darkened(0.12)), Vector3(-0.32, 0.05, 0.05), Vector3(0, 0, 18))
	return part.faceted().mesh()
