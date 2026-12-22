class_name ProjectileDefinition
extends Resource
## A shot that flies until it hits a foe or runs out of range.

@export var hit: HitDefinition
@export var speed := 16.0
@export var lifetime := 1.6
@export var size := 0.25
## How quickly it turns toward its target, in degrees per second.
@export var homing := 0.0
