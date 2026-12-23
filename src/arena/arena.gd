class_name Arena
extends Place
## The council court on its island: what is solid, and which scenery shows who rules.

@export var mood: RegimeMood
@export var floor_slab: CourtFloor
@export var stones: EmblemStones
@export var wheel: SkyWheel
@export var meadow: Meadow
@export var petals: Petals
@export var motes: Motes
@export var atmosphere: Atmosphere


func _ready() -> void:
	_add_solid(Vector3(60, 1, 60), Vector3(0, -0.5, 0), 0.0, Ground.SOLID | Ground.OPAQUE)
	_add_floor_for_particles()
	for emblem in Emblem.ALL:
		var outward := Court.direction_of(emblem)
		_add_solid(Vector3(Court.corner_radius() + 2.0, 8.0, 1.0), outward * (Court.APOTHEM + 0.5) + Vector3.UP * 4.0, Court.yaw_of(emblem))


func _process(delta: float) -> void:
	Wind.advance(delta)


func watch(compass: Compass) -> void:
	compass.regime_changed.connect(func(change: RegimeChange) -> void: _show_ruler(change.current))
	compass.regime_fell.connect(func(_previous: Emblem.Id) -> void: _show_ruler(Emblem.Id.NONE))


## Not too close to the walls.
func has_room_at(spot: Vector3) -> bool:
	return Vector2(spot.x, spot.z).length() < Court.APOTHEM - 2.5


## Two emblems from the start, so enemies can react on the player as well.
func inhabitants() -> Array[Inhabitant]:
	const GRUNT := preload("res://data/enemies/grunt.tres")
	const CASTER := preload("res://data/enemies/caster.tres")
	return [
		Inhabitant.new(GRUNT, Emblem.Id.TORCH, Vector3(-2.5, 0, -1.5)), Inhabitant.new(GRUNT, Emblem.Id.SWIFT, Vector3(2.5, 0, -1.5)),
		Inhabitant.new(CASTER, Emblem.Id.CRADLE, Vector3(0, 0, -3)),
	]


func show_quality(quality: GraphicsQuality, advanced: bool) -> void:
	atmosphere.show_quality(quality, advanced)
	meadow.show_foliage(quality.foliage)
	petals.show_foliage(quality.foliage)
	motes.show_effects(quality.effects)
	WorldMaterial.show_detail(quality.surface_detail, quality.reflections != GraphicsQuality.Reflections.OFF)


func _show_ruler(ruler: Emblem.Id) -> void:
	mood.show_ruler(ruler)
	floor_slab.show_ruler(ruler)
	stones.show_ruler(ruler)
	wheel.show_ruler(ruler)


func _add_solid(size: Vector3, at: Vector3, yaw: float, layers := Ground.SOLID) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	var solid := StaticBody3D.new()
	solid.position = at
	solid.rotation.y = yaw
	solid.collision_layer = layers
	solid.add_child(collider)
	add_child(solid)


## Sparks bounce on this. Only Forward+ pays attention to it.
func _add_floor_for_particles() -> void:
	var slab := GPUParticlesCollisionBox3D.new()
	slab.size = Vector3(60, 1, 60)
	slab.position.y = -0.48
	add_child(slab)
