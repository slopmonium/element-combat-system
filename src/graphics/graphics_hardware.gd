class_name GraphicsHardware
## What this machine can draw, and a sensible preset to start from.

## Kinds of adapter, as RenderingServer.get_video_adapter_type() numbers them. Their enum
## belongs to RenderingDevice, a class that web builds lack.
const INTEGRATED := 1
const DISCRETE := 2
const SOFTWARE := 4


static func is_advanced() -> bool:
	return RenderingServer.get_current_rendering_method() == "forward_plus"


## Whether the game has a window of its own.
static func has_window() -> bool:
	return not (OS.has_feature("web") or OS.has_feature("mobile"))


static func suggested_preset() -> StringName:
	if OS.has_feature("web_android") or OS.has_feature("web_ios") or OS.has_feature("mobile"):
		return &"medium"
	return suggest(is_advanced(), RenderingServer.get_video_adapter_type())


static func suggest(advanced: bool, adapter: int) -> StringName:
	if not advanced:
		return &"high"
	match adapter:
		DISCRETE:
			return &"ultra"
		SOFTWARE:
			return &"low"
	return &"medium"
