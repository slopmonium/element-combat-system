class_name Sinking
extends Node
## What hangs in the air goes on falling while the lamp is near, and drifts back up later.

const FALL := 0.55 # metres a second, for something one can just stand on
const RISE := 0.8
const DEEPEST := 7.0
const PICKUP := 1.6

@export var circle: LampCircle

var _speeds: Dictionary[HungPiece, float] = {}


func _physics_process(delta: float) -> void:
	for piece: HungPiece in get_tree().get_nodes_in_group(HungPiece.GROUP):
		var sunk := piece.rest.origin.y - piece.position.y
		var falls := circle.touches(piece.global_position, piece.reach) and circle.lamp.is_carried()
		if not falls and sunk <= 0.0 and not _speeds.has(piece):
			continue
		var wanted := -FALL / piece.mass if falls and sunk < DEEPEST else (RISE if not falls else 0.0)
		var speed := move_toward(_speeds.get(piece, 0.0), wanted, PICKUP * delta)
		_speeds[piece] = speed
		piece.position.y = minf(piece.position.y + speed * delta, piece.rest.origin.y)
		if not falls and piece.position.y >= piece.rest.origin.y:
			_speeds.erase(piece)
