class_name UiRoom
## Tells whether the interface has too little height for its ordinary layouts, which is so on a
## phone. It asks for room and not for a device, so everything small enough gets the same.

## An ordinary layout has 720. Below this it would shrink too far to be read.
const LEAST := 612.0


static func is_tight(anyone: CanvasItem) -> bool:
	return anyone.get_viewport_rect().size.y < LEAST
