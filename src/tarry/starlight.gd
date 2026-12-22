class_name Starlight
extends Node
## Lets the one light of the night shine from where the star hangs, as seen from wherever the
## camera is. Shadows near the camera then fall away from the star, all around it.

## The light turns in steps this small, in radians, so that shadows keep still while it does.
const STEP := 0.004
## In the shade skin would turn red in a light this golden, so more of the blue is left on it.
const SKIN_SHADE := Vector4(0.62, 0.60, 1.0, 1.0)

@export var light: DirectionalLight3D
@export var world: WorldEnvironment

## 1 while the star is awake.
var awake := 1.0:
	set(value):
		awake = value
		_sky().set_shader_parameter(&"awake", value)

var _way := Vector3.ZERO


func _enter_tree() -> void:
	RenderingServer.global_shader_parameter_set(&"near_sun", Vector4(TownPlan.STAR.x, TownPlan.STAR.y, TownPlan.STAR.z, 1.0))
	RenderingServer.global_shader_parameter_set(&"skin_shade", SKIN_SHADE)


func _exit_tree() -> void:
	RenderingServer.global_shader_parameter_set(&"near_sun", Vector4.ZERO)
	RenderingServer.global_shader_parameter_set(&"skin_shade", Vector4(0.8, 0.5, 0.5, 1.0))


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var from := camera.global_position - camera.global_basis.z * 4.0
	var way := (TownPlan.STAR - from).normalized()
	# Straight above there would be no direction left for shadows to fall in.
	way = Vector3(way.x, clampf(way.y, 0.30, 0.90), way.z).normalized()
	if not _way.is_zero_approx() and _way.angle_to(way) < STEP:
		return
	_way = way
	light.global_basis = Basis.looking_at(-way)
	_sky().set_shader_parameter(&"star_way", (TownPlan.STAR - camera.global_position).normalized())


func _sky() -> ShaderMaterial:
	return world.environment.sky.sky_material
