class_name Lightness
extends Node3D
## Makes everyone weigh less, the nearer they are to where this stands.

## Share of the usual weight close by, and where that begins.
@export var least := 0.28
@export var near := 12.0
## Beyond this, things weigh what they always do.
@export var far := 56.0
@export var shells := 11


func _ready() -> void:
	var usual: float = ProjectSettings.get_setting("physics/3d/default_gravity")
	for index in shells:
		var radius := lerpf(far, near, float(index) / (shells - 1))
		var shell := Area3D.new()
		shell.gravity_space_override = Area3D.SPACE_OVERRIDE_REPLACE
		shell.gravity = usual * weight_at(radius)
		shell.priority = index + 1
		shell.collision_layer = 0
		shell.collision_mask = Actor.ACTOR_LAYER
		shell.monitorable = false
		var ball := SphereShape3D.new()
		ball.radius = radius
		var collider := CollisionShape3D.new()
		collider.shape = ball
		shell.add_child(collider)
		add_child(shell)


## The share of its weight something keeps at this distance.
func weight_at(distance: float) -> float:
	return clampf(remap(distance, near, far, least, 1.0), least, 1.0)
