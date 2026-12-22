class_name ParticleBurst
extends GPUParticles3D
## Loose matter thrown out once, after which the burst removes itself.

const SPARK := preload("res://assets/shaders/effects/spark.gdshader")
const DUST := preload("res://assets/shaders/effects/dust.gdshader")

static var _meshes: Dictionary[StringName, QuadMesh] = {}
## The engine drops a flight's shader together with the last burst that uses it, and has to
## prepare it again for the next. One flight of each kind stays, so that this never happens.
static var _kept: Dictionary[StringName, ParticleProcessMaterial] = {}
static var _fading: GradientTexture1D
static var _growing: CurveTexture


## Hot slivers that arc, bounce and die. [param along] is the way most of them fly.
static func sparks(color: Color, count: int, speed: float, along := Vector3.UP) -> ParticleBurst:
	var flight := _flight(color, 0.9)
	flight.direction = along
	flight.spread = 70.0
	flight.initial_velocity_min = speed * 0.35
	flight.initial_velocity_max = speed
	flight.gravity = Vector3.DOWN * 13.0
	flight.damping_min = 0.5
	flight.damping_max = 2.0
	flight.collision_mode = ParticleProcessMaterial.COLLISION_RIGID
	flight.collision_bounce = 0.45
	flight.collision_friction = 0.2
	var burst := ParticleBurst.new(_keep(&"spark", flight), _mesh(&"spark", Vector2(0.065, 0.6), SPARK), count, 0.75)
	burst.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD_Y_TO_VELOCITY
	return burst


## Embers that swirl upward from a circle.
static func embers(color: Color, count: int, radius: float, seconds := 1.5) -> ParticleBurst:
	var flight := _flight(color, 0.7)
	flight.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	flight.emission_ring_axis = Vector3.UP
	flight.emission_ring_radius = radius
	flight.emission_ring_inner_radius = radius * 0.2
	flight.emission_ring_height = 0.2
	flight.spread = 25.0
	flight.initial_velocity_min = 1.0
	flight.initial_velocity_max = 3.6
	flight.gravity = Vector3.UP * 0.9
	flight.turbulence_enabled = true
	flight.turbulence_noise_strength = 2.2
	flight.turbulence_noise_scale = 3.0
	flight.turbulence_influence_min = 0.08
	flight.turbulence_influence_max = 0.22
	var burst := ParticleBurst.new(_keep(&"ember", flight), _mesh(&"ember", Vector2(0.24, 0.24), SPARK), count, seconds)
	burst.explosiveness = 0.7
	burst.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD
	return burst


## Dust rolling out along the ground.
static func dust(count: int, speed: float) -> ParticleBurst:
	var flight := _flight(Color.WHITE, 1.0)
	flight.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	flight.emission_sphere_radius = 0.25
	flight.direction = Vector3.RIGHT
	flight.spread = 180.0
	flight.flatness = 0.9
	flight.initial_velocity_min = speed * 0.4
	flight.initial_velocity_max = speed
	flight.gravity = Vector3.UP * 0.35
	flight.damping_min = speed * 1.2
	flight.damping_max = speed * 1.8
	flight.scale_curve = _growth()
	return ParticleBurst.new(_keep(&"dust", flight), _mesh(&"dust", Vector2(1.7, 1.7), DUST), count, 0.8)


func _init(flight: ParticleProcessMaterial = null, mesh: Mesh = null, count := 8, seconds := 1.0) -> void:
	process_material = flight
	draw_pass_1 = mesh
	amount = count
	lifetime = seconds
	one_shot = true
	explosiveness = 0.95
	randomness = 0.4
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	visibility_aabb = AABB(Vector3.ONE * -7.0, Vector3.ONE * 14.0)
	finished.connect(queue_free)


## Fades to nothing over its life.
static func _flight(color: Color, smallest: float) -> ParticleProcessMaterial:
	var flight := ParticleProcessMaterial.new()
	flight.color = Color(color, 1.0)
	flight.scale_min = smallest * 0.5
	flight.scale_max = smallest * 1.2
	flight.color_ramp = _fade()
	return flight


static func _keep(kind: StringName, flight: ParticleProcessMaterial) -> ParticleProcessMaterial:
	if not _kept.has(kind):
		_kept[kind] = flight
	return flight


static func _fade() -> GradientTexture1D:
	if _fading == null:
		var fade := Gradient.new()
		fade.colors = [Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)]
		fade.offsets = [0.0, 0.45, 1.0]
		_fading = GradientTexture1D.new()
		_fading.gradient = fade
		_fading.width = 32
	return _fading


static func _growth() -> CurveTexture:
	if _growing == null:
		var curve := Curve.new()
		curve.add_point(Vector2(0, 0.35))
		curve.add_point(Vector2(1, 1.0))
		_growing = CurveTexture.new()
		_growing.curve = curve
	return _growing


static func _mesh(kind: StringName, size: Vector2, shader: Shader) -> QuadMesh:
	if not _meshes.has(kind):
		var quad := QuadMesh.new()
		quad.size = size
		var material := ShaderMaterial.new()
		material.shader = shader
		if kind == &"ember":
			material.set_shader_parameter(&"roundness", 1.0)
		if kind == &"dust":
			material.set_shader_parameter(&"noise", EffectFactory.NOISE)
		quad.material = material
		_meshes[kind] = quad
	return _meshes[kind]
