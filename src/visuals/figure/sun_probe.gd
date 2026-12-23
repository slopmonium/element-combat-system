class_name SunProbe
extends RayCast3D
## Finds out whether the sun shines on a figure. Skin takes no shadows from the figure itself,
## which would cut its face to pieces, so it has to be told about those of the world.

const SUN := &"sun" ## the group of the light that counts
const HEART := Vector3(0, 1.3, 0)
const FAR := 60.0
const CHANGE := 0.15 ## seconds to step into the shade

var sunlit := 1.0

var _sun: Node3D


func _init() -> void:
	top_level = true
	collision_mask = Ground.OPAQUE
	hit_from_inside = false


func _ready() -> void:
	_sun = get_tree().get_first_node_in_group(SUN)
	enabled = _sun != null


## Call it once a picture, with the place of the figure.
func advance(figure: Vector3, delta: float) -> void:
	if not enabled:
		return
	global_position = figure + HEART
	target_position = _sun.global_basis.z.normalized() * FAR
	sunlit = move_toward(sunlit, 0.0 if is_colliding() else 1.0, delta / CHANGE)
