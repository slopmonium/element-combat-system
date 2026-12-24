class_name PlaceDefinition
extends Resource
## A place one can travel to: its scene, and how it introduces itself.

@export var id: StringName
@export var title := ""
@export_multiline var summary := ""
## Shown while it loads.
@export var caption := ""
@export_file("*.tscn") var scene := ""
## Whether the wheel of ideologies matters here even when nobody fights.
@export var political := true
## Whether foes can be called up here, to try things out.
@export var training := false
## Its position in the list.
@export var order := 0
