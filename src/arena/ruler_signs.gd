class_name RulerSigns
extends Node
## Shows who rules on everything around the court that can: the light, the floor, the stones
## and the wheel in the sky.

@export var mood: RegimeMood
@export var floor_slab: CourtFloor
@export var stones: EmblemStones
@export var wheel: SkyWheel


func follow(compass: Compass) -> void:
	compass.regime_changed.connect(func(change: RegimeChange) -> void: _show(change.current))
	compass.regime_fell.connect(func(_previous: Emblem.Id) -> void: _show(Emblem.Id.NONE))


func _show(ruler: Emblem.Id) -> void:
	mood.show_ruler(ruler)
	floor_slab.show_ruler(ruler)
	stones.show_ruler(ruler)
	wheel.show_ruler(ruler)
