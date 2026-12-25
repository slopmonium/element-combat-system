class_name LobLook
extends Node3D
## Something thrown that turns over and over as it flies, with a tail of light: a jug of burning oil, or
## a splinter of crystal.

const CLAY := Color("9a6a48")
const RAG := Color("e8dfca")
## Whole turns on its way.
const TURNS := 2.25
const FLAME := 0.17

const SPLINTER := 0.95

static var _shapes: Dictionary[BlastDefinition.Style, PartMesh] = {}

var _thrown: MeshInstance3D
var _flight: float
var _tilt: Basis
var _age := 0.0


func _init(style: BlastDefinition.Style, color: Color, flight: float) -> void:
	_flight = flight
	_tilt = Basis(Vector3.UP, randf() * TAU)
	_thrown = _shape_of(style).build(FigureMaterial.for_prop(color))
	add_child(_thrown)
	add_child(ProjectileLook.new(FLAME, color))


func _process(delta: float) -> void:
	_age += delta
	_thrown.basis = _tilt * Basis(Vector3.RIGHT, _age / _flight * TURNS * TAU)


static func _shape_of(style: BlastDefinition.Style) -> PartMesh:
	if not _shapes.has(style):
		_shapes[style] = _splinter() if style == BlastDefinition.Style.CRYSTAL else _jug()
	return _shapes[style]


static func _jug() -> PartMesh:
	var jug := PartMesh.new()
	jug.loft([[-0.09, 0.03, 0.03], [-0.06, 0.07, 0.07], [0.0, 0.092, 0.092], [0.055, 0.07, 0.07], [0.085, 0.026, 0.026], [0.12, 0.034, 0.034]], FigurePaint.cloth(CLAY), 8)
	jug.cone(0.094, 0.094, 0.03, FigurePaint.tint(), Vector3.ZERO)
	jug.cone(0.0, 0.034, 0.13, FigurePaint.cloth(RAG), Vector3(0, 0.18, 0))
	return jug


static func _splinter() -> PartMesh:
	return PartMesh.new().merge(Crystals.splinter(), Transform3D(Basis.from_scale(Vector3.ONE * SPLINTER), Vector3.ZERO))
