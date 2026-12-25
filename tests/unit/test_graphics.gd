extends TestCase
## Presets, what each renderer offers, saving, and what is given up under strain.

const PATH := "user://test_graphics.cfg"
const Q := preload("res://src/graphics/graphics_quality.gd")


func after_each() -> void:
	if FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(PATH)


func test_every_preset_has_only_values_that_can_be_chosen() -> void:
	for quality in GraphicsCatalog.presets():
		for option in GraphicsCatalog.quality_options(true):
			check(quality.get(option.property) in option.values, "%s: %s" % [quality.id, option.property])


func test_browsers_are_not_offered_what_needs_the_advanced_renderer() -> void:
	var offered := GraphicsCatalog.quality_options(false).map(func(option: GraphicsOption) -> StringName: return option.property)
	check(&"global_light" not in offered, "no SDFGI")
	check(&"light_shafts" not in offered, "no light shafts")
	check(&"occlusion" in offered, "ambient occlusion works in both")
	check(not GraphicsCatalog.is_available(&"ultra", false), "no Ultra")


func test_a_quality_from_the_desktop_is_fitted_to_the_browser() -> void:
	var fitted := GraphicsCatalog.fitted(GraphicsCatalog.preset(&"ultra"), false)
	check_equal(fitted.global_light, Q.GlobalLight.SIMPLE, "no SDFGI")
	check_equal(fitted.reflections, Q.Reflections.SKY, "the best that is left")
	check_equal(fitted.light_shafts, false, "no light shafts")
	check_equal(fitted.foliage, Q.Foliage.FULL, "one step down")
	check_equal(GraphicsCatalog.preset(&"ultra").global_light, Q.GlobalLight.SDFGI, "the preset is untouched")


func test_own_settings_survive_a_restart() -> void:
	var quality := GraphicsCatalog.preset(&"high").duplicate() as GraphicsQuality
	quality.shadows = Q.Shadows.LOW
	quality.render_scale = 0.77
	var display := DisplayChoices.new()
	display.frame_limit = 60
	display.adaptive = false
	GraphicsStore.new(PATH).save(quality, &"", display)
	var again := GraphicsStore.new(PATH)
	check(GraphicsCatalog.are_equal(again.load_quality(), quality), "same quality")
	check_equal(again.load_display().frame_limit, 60, "frame limit")
	check_equal(again.load_display().adaptive, false, "adaptive")


func test_nonsense_in_the_file_is_ignored() -> void:
	var file := ConfigFile.new()
	file.set_value("quality", "shadows", 99)
	file.set_value("quality", "glow", "maybe")
	file.set_value("display", "frame_limit", -5)
	file.save(PATH)
	var store := GraphicsStore.new(PATH)
	check(GraphicsCatalog.are_equal(store.load_quality(), GraphicsQuality.new()), "defaults instead")
	check_equal(store.load_display().frame_limit, 0, "no limit instead")


func test_settings_know_which_preset_they_match() -> void:
	var settings := GraphicsSettings.new()
	settings.store = GraphicsStore.new(PATH)
	settings.advanced = true
	settings.recall()
	settings.choose_preset(&"medium")
	check_equal(settings.preset, &"medium", "chosen")
	var shadows := GraphicsCatalog.quality_options(true).filter(func(option: GraphicsOption) -> bool: return option.property == &"shadows")[0] as GraphicsOption
	settings.choose(shadows, Q.Shadows.ULTRA)
	check_equal(settings.preset, &"", "its own mix now")
	settings.choose(shadows, Q.Shadows.MEDIUM)
	check_equal(settings.preset, &"medium", "back to the preset")
	settings.free()


func test_relief_only_ever_takes_away() -> void:
	for quality in GraphicsCatalog.presets():
		for step in range(1, QualityRelief.STEPS + 1):
			var before := QualityRelief.eased(quality, step - 1)
			var after := QualityRelief.eased(quality, step)
			for option in GraphicsCatalog.quality_options(true):
				check(option.index_in(after) <= option.index_in(before), "%s, step %d: %s" % [quality.id, step, option.property])


## New shader programs stall a browser for seconds. Whether a setting needs any was measured there:
## those listed do not, but for occlusion, whose single one `GraphicsDirector.rehearsal` prepares.
## Measure a setting before adding it, by counting `linkProgram` while it changes.
func test_relief_needs_no_new_shaders_in_a_browser() -> void:
	const HARMLESS: Array[StringName] = [&"render_scale", &"antialiasing", &"shadow_limit", &"occlusion", &"reflections", &"glow", &"surface_detail", &"effects", &"foliage", &"view_distance"]
	for preset in GraphicsCatalog.presets():
		var quality := GraphicsCatalog.fitted(preset, false)
		for step in range(1, QualityRelief.STEPS + 1):
			var eased := QualityRelief.eased(quality, step)
			for property in quality.get_property_list():
				if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and property.name not in HARMLESS:
					check_equal(eased.get(property.name), quality.get(property.name), "%s, step %d: %s" % [quality.id, step, property.name])


func test_relief_makes_shadows_smaller() -> void:
	var high := GraphicsCatalog.preset(&"high")
	check_equal(high.shadow_extent(), Q.Shadows.HIGH, "nothing given up")
	check_equal(QualityRelief.eased(high, 3).shadow_extent(), Q.Shadows.MEDIUM, "smaller")
	check_equal(QualityRelief.eased(high, 4).shadow_extent(), Q.Shadows.LOW, "smallest")
	check_equal(QualityRelief.eased(GraphicsCatalog.preset(&"low"), 3).shadow_extent(), Q.Shadows.LOW, "never larger than chosen")


func test_a_strong_machine_starts_on_ultra() -> void:
	check_equal(GraphicsHardware.suggest(true, GraphicsHardware.DISCRETE), &"ultra", "graphics card")
	check_equal(GraphicsHardware.suggest(true, GraphicsHardware.INTEGRATED), &"medium", "built-in graphics")
	check_equal(GraphicsHardware.suggest(false, 0), &"high", "browser")
