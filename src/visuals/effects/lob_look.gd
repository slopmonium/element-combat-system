class_name LobLook
extends Node3D
## A jug of burning oil that turns over and over as it flies, and trails fire.

const CLAY := Color("9a6a48")
const RAG := Color("e8dfca")
## Whole turns on its way.
const TURNS := 2.25
const FLAME := 0.17

static var _shape: PartMesh

var _jug: MeshInstance3D
var _flight: float
var _tilt: Basis
var _age := 0.0


func _init(color: Color, flight: float) -> void:
	_flight = flight
	_tilt = Basis(Vector3.UP, randf() * TAU)
	_jug = _made().build(FigureMaterial.for_prop(color))
	add_child(_jug)
	add_child(ProjectileLook.new(FLAME, color))


func _process(delta: float) -> void:
	_age += delta
	_jug.basis = _tilt * Basis(Vector3.RIGHT, _age / _flight * TURNS * TAU)


static func _made() -> PartMesh:
	if _shape == null:
		_shape = PartMesh.new()
		_shape.loft([[-0.09, 0.03, 0.03], [-0.06, 0.07, 0.07], [0.0, 0.092, 0.092], [0.055, 0.07, 0.07], [0.085, 0.026, 0.026], [0.12, 0.034, 0.034]], FigurePaint.cloth(CLAY), 8)
		_shape.cone(0.094, 0.094, 0.03, FigurePaint.tint(), Vector3.ZERO)
		_shape.cone(0.0, 0.034, 0.13, FigurePaint.cloth(RAG), Vector3(0, 0.18, 0))
	return _shape
