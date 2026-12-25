class_name CrownLook
extends MeshInstance3D
## The crown that the Heirs fight over. Its origin is where it sits on a head, and it was made for a ruler
## larger than any of them.

const GOLD := Color("f0bd52")
const OLD_GOLD := Color("b27c30")
const VELVET := Color("5a2547")
const FUR := Color("f4eee2")
const BAND := 0.152
const TALL := 0.062
const POINTS := 8

static var _shape: ArrayMesh


func _init(tint := Color.WHITE) -> void:
	if _shape == null:
		_shape = _built()
	mesh = _shape
	material_override = FigureMaterial.for_prop(tint)


## A band with a rim of fur, points that lean outward, high and low by turns, and a jewel under each high one.
static func _built() -> ArrayMesh:
	var part := PartMesh.new()
	part.loft([[-0.020, BAND * 0.90, BAND * 0.98], [-0.018, BAND * 1.10, BAND * 1.18], [0.012, BAND * 1.13, BAND * 1.21], [0.022, BAND, BAND * 1.08]], FigurePaint.cloth(FUR), 16)
	part.loft([[0.015, BAND, BAND * 1.08], [TALL, BAND * 1.04, BAND * 1.12]], FigurePaint.metal(GOLD), 16)
	part.loft([[TALL, BAND * 0.96, BAND * 1.04], [TALL + 0.075, BAND * 0.90, BAND * 0.97], [TALL + 0.115, BAND * 0.40, BAND * 0.43], [TALL + 0.12, 0.001, 0.001]], FigurePaint.cloth(VELVET), 12)
	for index in POINTS:
		var way := Vector3.FORWARD.rotated(Vector3.UP, TAU * index / POINTS)
		var high := index % 2 == 0
		var foot := Vector3(way.x, 0.0, way.z * 1.08) * BAND * 1.02 + Vector3.UP * 0.045
		var tip := foot + way * (0.055 if high else 0.028) + Vector3.UP * (0.215 if high else 0.105)
		part.sweep([foot, foot.lerp(tip, 0.45), tip], [0.046 if high else 0.036, 0.026 if high else 0.020, 0.004], FigurePaint.metal(GOLD if high else OLD_GOLD), way, 0.34, 4)
		if high:
			part.ball(0.020, FigurePaint.metal(GOLD), tip)
			part.ball(0.019, FigurePaint.glow(), foot + way * 0.012 - Vector3.UP * 0.006, Vector3(1.0, 1.25, 1.0))
	return part.faceted().mesh()
