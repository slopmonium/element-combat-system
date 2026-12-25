class_name Sweep
extends RefCounted
## How a weapon travels through a blow, for whoever draws its trace. The directions are the
## fighter's own, who faces -Z.

## What the weapon turns about, by the right-hand rule. Zero for a thrust.
var axis: Vector3
## Where the middle of its path is, seen from the chest. For a thrust, where it goes.
var middle: Vector3
## How far it turns, in degrees.
var turn: float
## Where the part of the body is that it starts from, as seen from the feet. Zero stands for the chest
## of somebody upright.
var from := Vector3.ZERO


func _init(turning_about: Vector3, through: Vector3, degrees := 0.0) -> void:
	axis = turning_about
	middle = through
	turn = degrees


func is_thrust() -> bool:
	return axis.is_zero_approx()
