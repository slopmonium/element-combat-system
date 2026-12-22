class_name Arena
extends Node3D
## The council court on its island: what is solid, and which scenery shows who rules.

@export var mood: RegimeMood
@export var floor_slab: CourtFloor
@export var stones: EmblemStones
@export var wheel: SkyWheel
@export var meadow: Meadow
@export var world: WorldEnvironment


func _ready() -> void:
	_add_solid(Vector3(60, 1, 60), Vector3(0, -0.5, 0), 0.0)
	for emblem in Emblem.ALL:
		var outward := Court.direction_of(emblem)
		_add_solid(Vector3(Court.corner_radius() + 2.0, 8.0, 1.0), outward * (Court.APOTHEM + 0.5) + Vector3.UP * 4.0, Court.yaw_of(emblem))


func watch(compass: Compass) -> void:
	compass.regime_changed.connect(func(change: RegimeChange) -> void: _show_ruler(change.current))
	compass.regime_fell.connect(func(_previous: Emblem.Id) -> void: _show_ruler(Emblem.Id.NONE))


## Gives up detail for speed. Level 0 is everything.
func simplify(level: int) -> void:
	meadow.thin_to(1.0 if level < 2 else 0.5 if level < 4 else 0.2)
	world.environment.glow_enabled = level < 2


func _show_ruler(ruler: Emblem.Id) -> void:
	mood.show_ruler(ruler)
	floor_slab.show_ruler(ruler)
	stones.show_ruler(ruler)
	wheel.show_ruler(ruler)


func _add_solid(size: Vector3, at: Vector3, yaw: float) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	var solid := StaticBody3D.new()
	solid.position = at
	solid.rotation.y = yaw
	solid.add_child(collider)
	add_child(solid)
