class_name Motes
extends GPUParticles3D
## Pollen glinting in the sun, in the ruler's colour once someone rules.

const SHADER := preload("res://assets/shaders/world/mote.gdshader")
const SPREAD := Vector3(20, 4, 20)
const COUNTS: PackedInt32Array = [0, 140, 420]


func _ready() -> void:
	lifetime = 9.0
	preprocess = 9.0
	position.y = SPREAD.y + 0.3
	visibility_aabb = AABB(-SPREAD * 1.4, SPREAD * 2.8)
	process_material = _drift()
	var dot := QuadMesh.new()
	dot.size = Vector2.ONE * 0.09
	var material := ShaderMaterial.new()
	material.shader = SHADER
	dot.material = material
	draw_pass_1 = dot
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gi_mode = GeometryInstance3D.GI_MODE_DISABLED


func show_effects(effects: GraphicsQuality.Effects) -> void:
	visible = COUNTS[effects] > 0
	emitting = visible
	if visible and amount != COUNTS[effects]:
		amount = COUNTS[effects]


static func _drift() -> ParticleProcessMaterial:
	var drift := ParticleProcessMaterial.new()
	drift.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	drift.emission_box_extents = SPREAD
	drift.gravity = Vector3(0.05, 0.02, 0.03)
	drift.initial_velocity_min = 0.05
	drift.initial_velocity_max = 0.25
	drift.spread = 180.0
	drift.scale_min = 0.4
	drift.scale_max = 1.0
	drift.turbulence_enabled = true
	drift.turbulence_noise_strength = 0.35
	drift.turbulence_noise_scale = 2.5
	drift.turbulence_influence_min = 0.04
	drift.turbulence_influence_max = 0.10
	return drift
