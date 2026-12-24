class_name GroundFire
extends Node3D
## Flames that stand on a patch of ground and lick upward for as long as it burns.

## Radius, against that of the patch, and height in metres of each ring of flames.
const RINGS: Array[Vector2] = [Vector2(0.88, 0.8), Vector2(0.55, 1.2), Vector2(0.2, 1.5)]
const CLOSING := Vector2(1.0, 0.86)
const RAGGED := 0.62


func _init(reach: float, color: Color) -> void:
	for index in RINGS.size():
		var flames := Fumes.new(CLOSING, color.lightened(0.12 * index), randf(), RAGGED)
		var wide := RINGS[index].x * reach
		flames.basis = Basis(Vector3.RIGHT, PI / 2.0).scaled_local(Vector3(wide, wide, RINGS[index].y))
		add_child(flames)
