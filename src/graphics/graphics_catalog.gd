class_name GraphicsCatalog
## Every graphics setting there is. [code]advanced[/code] is true for the Forward+ renderer,
## which desktop builds use. Browsers can only run the simpler one.

const Q := preload("res://src/graphics/graphics_quality.gd")
const FOLDER := "res://data/graphics/"
const PRESETS: Array[StringName] = [&"low", &"medium", &"high", &"ultra"]
## Presets that need the advanced renderer.
const ADVANCED: Array[StringName] = [&"ultra"]


static func presets() -> Array[GraphicsQuality]:
	var found: Array[GraphicsQuality] = []
	for id in PRESETS:
		found.append(preset(id))
	return found


static func preset(id: StringName) -> GraphicsQuality:
	return load(FOLDER + id + ".tres") as GraphicsQuality


static func is_available(id: StringName, advanced: bool) -> bool:
	return advanced or id not in ADVANCED


## The settings worth showing.
static func quality_options(advanced: bool) -> Array[GraphicsOption]:
	return _all(advanced).filter(func(option: GraphicsOption) -> bool: return not option.is_moot())


## [param windowed] is false where the browser or phone owns the window.
static func display_options(windowed: bool) -> Array[GraphicsOption]:
	var options: Array[GraphicsOption] = [
		GraphicsOption.new(&"fullscreen", "Window", "").offer("Windowed", false).offer("Fullscreen", true, windowed),
		GraphicsOption.new(&"vsync", "V-Sync", "Shows only whole frames.").offer("Off", false).offer("On", true, windowed),
		GraphicsOption.new(&"frame_limit", "Frame limit", "Saves power and heat.")
			.offer("30", 30).offer("60", 60).offer("120", 120, windowed).offer("144", 144, windowed).offer("None", 0),
		GraphicsOption.new(&"adaptive", "Adapt to frame rate", "Gives up detail when frames run slow.").offer("Off", false).offer("On", true),
		GraphicsOption.new(&"burst_camera", "Burst camera", "Films ultimates from close by. Off leaves the view to you.").offer("Off", false).offer("On", true),
		GraphicsOption.new(&"show_frame_rate", "Frame rate counter", "").offer("Off", false).offer("On", true),
	]
	return options.filter(func(option: GraphicsOption) -> bool: return not option.is_moot())


## Makes a quality from elsewhere, such as a preset, possible on this renderer.
static func fitted(quality: GraphicsQuality, advanced: bool) -> GraphicsQuality:
	var result := quality.duplicate() as GraphicsQuality
	for option in _all(advanced):
		option.fit(result)
	return result


static func are_equal(one: GraphicsQuality, other: GraphicsQuality) -> bool:
	return quality_options(true).all(func(option: GraphicsOption) -> bool:
		return is_same(one.get(option.property), other.get(option.property)))


static func _all(advanced: bool) -> Array[GraphicsOption]:
	return [
		GraphicsOption.new(&"render_scale", "Render scale", "Draws the world smaller and enlarges it. The interface stays sharp.")
			.offer("50%", 0.5).offer("67%", 0.67).offer("77%", 0.77).offer("85%", 0.85).offer("100%", 1.0),
		GraphicsOption.new(&"upscaling", "Upscaling", "How a smaller picture is enlarged. FSR 2 also smooths edges.")
			.offer("Plain", Q.Upscaling.PLAIN).offer("FSR 1", Q.Upscaling.FSR1, advanced).offer("FSR 2", Q.Upscaling.FSR2, advanced),
		GraphicsOption.new(&"antialiasing", "Anti-aliasing", "Smooths jagged edges.")
			.offer("Off", Q.Antialiasing.OFF).offer("MSAA 2x", Q.Antialiasing.MSAA_2X).offer("MSAA 4x", Q.Antialiasing.MSAA_4X)
			.offer("MSAA 8x", Q.Antialiasing.MSAA_8X, advanced).offer("TAA", Q.Antialiasing.TAA, advanced),
		GraphicsOption.new(&"shadows", "Shadows", "Sharpness and reach of shadows.")
			.offer("Low", Q.Shadows.LOW).offer("Medium", Q.Shadows.MEDIUM).offer("High", Q.Shadows.HIGH).offer("Ultra", Q.Shadows.ULTRA, advanced),
		GraphicsOption.new(&"global_light", "Global illumination", "Light that bounces between surfaces, using SDFGI.")
			.offer("Off", Q.GlobalLight.SIMPLE).offer("SDFGI", Q.GlobalLight.SDFGI, advanced).offer("SDFGI fine", Q.GlobalLight.SDFGI_FINE, advanced),
		GraphicsOption.new(&"occlusion", "Ambient occlusion", "Soft shade where surfaces meet. Indirect also carries colour between them.")
			.offer("Off", Q.Occlusion.OFF).offer("On", Q.Occlusion.CONTACT).offer("Indirect", Q.Occlusion.INDIRECT, advanced),
		GraphicsOption.new(&"reflections", "Reflections", "What puddles and metal reflect.")
			.offer("Off", Q.Reflections.OFF).offer("Sky", Q.Reflections.SKY).offer("Scene", Q.Reflections.SCREEN, advanced).offer("Scene, fine", Q.Reflections.SCREEN_FINE, advanced),
		GraphicsOption.new(&"light_shafts", "Light shafts", "Sunbeams and mist in the air.")
			.offer("Off", false).offer("On", true, advanced),
		GraphicsOption.new(&"glow", "Glow", "Bright things bleed light.").offer("Off", false).offer("On", true),
		GraphicsOption.new(&"surface_detail", "Surface detail", "Relief and shine on stone, earth, bark and metal.").offer("Painted", false).offer("Detailed", true),
		GraphicsOption.new(&"effects", "Effects", "Sparks and dust. Cinematic adds more of them, and light from attacks.")
			.offer("Simple", Q.Effects.SIMPLE).offer("Sparks", Q.Effects.SPARKS).offer("Cinematic", Q.Effects.CINEMATIC),
		GraphicsOption.new(&"foliage", "Foliage", "How much grass, flowers and blossom.")
			.offer("Sparse", Q.Foliage.SPARSE).offer("Half", Q.Foliage.HALF).offer("Full", Q.Foliage.FULL).offer("Lush", Q.Foliage.LUSH, advanced),
		GraphicsOption.new(&"view_distance", "View distance", "How far away trees and hills keep their full shape.")
			.offer("Near", Q.ViewDistance.NEAR).offer("Medium", Q.ViewDistance.MEDIUM).offer("Far", Q.ViewDistance.FAR),
	]
