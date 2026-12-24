class_name ChoiceRing
extends MeshInstance3D
## A golden ring on the ground, around the feet of the chosen one.

const RADIUS := 0.4
const WIDTH := 0.022


func _init() -> void:
	var path: PackedVector3Array = []
	var widths: PackedFloat32Array = []
	for step in 49:
		path.append(Vector3(sin(step * TAU / 48.0), 0.0, cos(step * TAU / 48.0)) * RADIUS)
		widths.append(WIDTH)
	mesh = PartMesh.new().sweep(path, widths, FigurePaint.metal(EmblemCatalog.color_of(Emblem.Id.CROWN)), Vector3.UP, 0.5).mesh()
	material_override = FigureMaterial.for_prop()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	position.y = 0.01
