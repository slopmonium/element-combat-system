class_name HungPiece
extends AnimatableBody3D
## Something that was thrown up when the star came down, and stopped on its way.

const GROUP := &"hung"

## How heavy it is, for whoever moves it. A stone one can stand on is 1.
var mass := 1.0
## How far from its middle its edge is, about.
var reach := 1.0
## Where it stopped.
var rest := Transform3D.IDENTITY


func _init(title: String, raise: Callable, material: Material, wide := 1.0, heavy := 1.0) -> void:
	name = title.to_pascal_case()
	reach = wide
	mass = heavy
	sync_to_physics = false
	Structure.fill(self, "tarry_" + title, raise, material)


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	rest = transform
