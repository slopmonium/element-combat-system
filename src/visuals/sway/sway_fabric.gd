class_name SwayFabric
extends Resource
## How cloth or hair behaves when it swings, however it is cut.

## Joints are named after it: title, column and row, such as "cape_0_2".
@export var title: StringName
## How strongly it returns to its shape, how much the air holds it back, how heavy it is,
## and how thick it is where it touches the body.
@export var stiffness := 0.4
@export var drag := 0.25
@export var gravity := 0.8
@export var thickness := 0.02
## The parts of the body it cannot pass through.
@export var blocked_by: Array[StringName] = []
## A skirt or a dress: the legs lift it after it swung.
@export var over_legs := false
