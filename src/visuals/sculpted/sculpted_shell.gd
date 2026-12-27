class_name SculptedShell
extends RefCounted
## The outer part of a sculpted figure: a mesh of its own on the same skeleton, which can fly off it in
## pieces. Without it the figure moves in another way, by the moves whose names end in "_bare".

const BARE := "_bare"
## The mark that tools/figures leaves on the mesh.
const MARK := "shell"
const OUTWARD := 7.0
const UPWARD := 5.0
const SPIN := 9.0

var is_gone := false

var _shapes: Array[MeshInstance3D] = [] # with the copy that throws its shadow
var _shell: MeshInstance3D


## [param shape] is the shell of the figure that it is in.
func _init(shape: MeshInstance3D) -> void:
	_shell = shape
	_shapes.assign([shape])
	var shadow := shape.get_node_or_null("../%s_shadow" % shape.name) as MeshInstance3D
	if shadow:
		_shapes.append(shadow)


## Null for a figure without one.
static func found_in(body: Node) -> SculptedShell:
	for shape: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		if is_shell(shape):
			return SculptedShell.new(shape)
	return null


static func is_shell(shape: MeshInstance3D) -> bool:
	return (shape.get_meta(&"extras", {}) as Dictionary).has(MARK)


## What a move is called now.
func name_of(move: StringName, moves: SculptedMoves) -> StringName:
	var bare := StringName(move + BARE)
	return bare if is_gone and moves.has(bare) else move


## Lets it fly off, away from [param heart]. [param carried] gives the place in the world to which a joint has
## taken the skeleton. The pieces are to be added by whoever asks.
func burst(heart: Vector3, carried: Callable, paint: Material) -> Array[LoosePiece]:
	is_gone = true
	var result: Array[LoosePiece] = []
	for piece in ShellPieces.of(_shell):
		var place: Transform3D = (carried.call(piece.joint) as Transform3D).translated_local(piece.middle)
		var away := (place.origin - heart).normalized() * OUTWARD * randf_range(0.7, 1.2)
		var spin := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * SPIN
		var loose := LoosePiece.new(piece.mesh, paint, away + Vector3.UP * randf_range(0.3, 1.0) * UPWARD, spin)
		loose.transform = place
		result.append(loose)
	for shape in _shapes:
		shape.hide()
	return result
