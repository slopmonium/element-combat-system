class_name ScaledRoom
extends Control
## Fills its parent, and never gets less room than it needs: where there is less, everything in
## it is drawn smaller.

var least := Vector2.ZERO


func _init(needed: Vector2) -> void:
	least = needed
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	(get_parent() as Control).resized.connect(_fit)
	_fit()


func _fit() -> void:
	var room := (get_parent() as Control).size
	if room.x <= 0.0 or room.y <= 0.0:
		return
	var share := minf(1.0, minf(room.x / least.x, room.y / least.y))
	scale = Vector2.ONE * share
	size = room / share
