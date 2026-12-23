class_name BurstDefinition
extends Resource
## How an ultimate is staged: the camera's shots and the scenery that goes with them. The
## ability itself knows nothing about it.

## The id of the ability.
@export var ability: StringName
@export var camera: CameraScene
## A scene whose root is a [BurstShow].
@export var show: PackedScene
## Whether the path of the weapon is drawn too when the blow lands.
@export var traces_weapon := true
