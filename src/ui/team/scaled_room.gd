class_name ScaledRoom
extends Control
## Fills an area, and never gets less room than it needs: where there is less, everything in it
## is drawn smaller.

var least := Vector2.ZERO
## What it fills. Its parent, if nothing else.
var area: Control


func _init(needed: Vector2, filled: Control = null) -> void:
	least = needed
	area = filled
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _enter_tree() -> void:
	if area == null:
		area = get_parent() as Control
	for control in _watched():
		control.item_rect_changed.connect(_fit)
	_fit()


func _exit_tree() -> void:
	for control in _watched():
		control.item_rect_changed.disconnect(_fit)


func _watched() -> Array[Control]:
	var parent := get_parent() as Control
	var result: Array[Control] = [parent]
	if area != parent:
		result.append(area)
	return result


func _fit() -> void:
	if not is_inside_tree():
		return # removed by whoever heard of the same change first
	if area.size.x <= 0.0 or area.size.y <= 0.0:
		return
	var share := minf(1.0, minf(area.size.x / least.x, area.size.y / least.y))
	scale = Vector2.ONE * share
	size = area.size / share
	position = (get_parent() as Control).get_global_transform().affine_inverse() * area.global_position
