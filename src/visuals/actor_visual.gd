class_name ActorVisual
extends Node3D
## What an actor needs from its looks. Extend this to plug in any kind of model.
##
## The built-in [FigureVisual] is assembled from shapes in code. [ModelVisual] wraps an
## imported scene with an AnimationPlayer. Set the scene in ActorDefinition.visual.

## A foot came down. It is up to the visual to raise it, and makes the step heard.
@warning_ignore("unused_signal")
signal stepped


## The looks of [param actor], or null.
static func of(actor: Node) -> ActorVisual:
	for child in actor.get_children():
		if child is ActorVisual:
			return child
	return null


## Does what takes long and is the same for all who look like this, so that nobody's arrival
## costs a frame. Works on one that is neither configured nor in the tree.
func prepare() -> void:
	pass


## Called once, before anything else. [param tint] is the emblem's colour.
func configure(_definition: ActorDefinition, _tint: Color) -> void:
	pass


## Plays a named action over [param seconds]. [param cues] are the moments its blows land.
func play_action(_animation: StringName, _seconds: float, _cues: PackedFloat32Array) -> void:
	pass


## Ends the current action early or on time, returning to movement.
func stop_action() -> void:
	pass


## 1.0 is normal. Attack speed changes it.
func set_action_speed(_speed: float) -> void:
	pass


## [param pace] is the share of normal walking speed.
func set_motion(_pace: float, _airborne: bool) -> void:
	pass


## [param course] is the angle to the left between where it looks and where it walks, in radians.
func set_course(_course: float) -> void:
	pass


## Runs for its life instead of just running.
func set_panicking(_panicking: bool) -> void:
	pass


func set_helpless(_helpless: bool) -> void:
	pass


## Whether it lies there with its eyes shut while it does nothing else.
func set_asleep(_asleep: bool) -> void:
	pass


func play_defeat() -> void:
	pass


## Shows the body giving way to a blow. [param push] is its direction in the world, about 1
## long for an ordinary hit.
func recoil(_push: Vector3) -> void:
	pass


## What it held in its right hand is gone, thrown away. It takes a new one by itself.
func let_go() -> void:
	pass


## How the weapons travel through the blow that lands right now. Empty if that is not known.
func sweeps() -> Array[Sweep]:
	return []


## Where a joint of the body is in the world, such as "head". Bodies that do not know it give
## the middle of the chest.
func joint(_title: StringName) -> Transform3D:
	return global_transform.translated_local(Vector3.UP * 1.2)


## Where breath comes out.
func mouth() -> Vector3:
	return joint(&"head").origin


## What burns on the body, such as the tips of its hair or a furnace, glows this strongly. 1 is usual.
func burn(_heat: float) -> void:
	pass


## All that has the emblem's colour shines of itself, from 0, as usual, to 1.
func shine(_strength: float) -> void:
	pass


## Loose clothes stream up as in a fall, as far as [param freed] says, and a cape that can opens
## like wings, as far as [param opened] says. Both from 0, as usual, to 1.
func ride_wind(_opened: float, _freed: float) -> void:
	pass


## A face for a scene to ask for, as [FaceShapes] knows them. Empty gives the face back.
func pull_face(_expression: StringName) -> void:
	pass


## Whoever is not really there throws no shadow.
func throw_no_shadow() -> void:
	pass


## Becomes this many times as large as usual.
func grow(_factor: float) -> void:
	pass


## Its outer part flies off, and whoever was inside goes on. [param tint] is the colour of their emblem.
func shed(_tint: Color) -> void:
	pass


## Tints the whole body briefly.
func flash(_color: Color, _seconds: float) -> void:
	pass
