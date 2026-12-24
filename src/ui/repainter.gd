class_name Repainter
extends RefCounted
## Lets a widget paint itself again only when something it shows has changed. Painting text and
## cards costs much more than looking whether they are still right.

var _shown: Array = []


## Call in every picture with all that the widget's painting depends on. Its size does not have
## to be among it, as Godot sees to that.
func keep(widget: CanvasItem, what: Array) -> void:
	what.append(widget.get_viewport_transform().get_scale()) # letters are made for one size
	if what != _shown:
		_shown = what
		widget.queue_redraw()
