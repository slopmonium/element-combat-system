class_name LampStrength
## How strong a lamp has to be to look the same in both renderers. Strengths are given as Compatibility
## needs them, which adds light to colours that are still in sRGB.

const ADVANCED := 0.27


static func of(strength: float) -> float:
	return strength * ADVANCED if GraphicsHardware.is_advanced() else strength
