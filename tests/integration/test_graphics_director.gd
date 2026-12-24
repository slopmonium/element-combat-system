extends TestCase
## What is drawn behind the loading screen, so that giving up detail later does not stall a fight.


class Scene extends Place:
	var shown: Array[GraphicsQuality] = []

	func show_quality(quality: GraphicsQuality, _advanced: bool) -> void:
		shown.append(quality)


func test_a_browser_draws_every_step_of_relief_while_loading() -> void:
	var director := _director(false, true)
	var steps := director.rehearsal()
	for step in steps:
		step.work.call()
	var shown := (director.place as Scene).shown
	check_equal(shown.size(), QualityRelief.STEPS + 1, "every step, and back again")
	for index in shown.size():
		check_equal(steps[index].needs_picture, index < QualityRelief.STEPS, "step %d is drawn" % index)
		var expected := QualityRelief.eased(director.settings.quality, (index + 1) % shown.size())
		check(GraphicsCatalog.are_equal(shown[index], expected), "picture %d" % index)
	check_equal(director.settings.relief, 0, "nothing was given up")
	_dismiss(director)


func test_nothing_is_rehearsed_that_never_comes() -> void:
	for director: GraphicsDirector in [_director(true, true), _director(false, false)]:
		check(director.rehearsal().is_empty(), "on the desktop, or where relief is switched off")
		_dismiss(director)


func _director(advanced: bool, adaptive: bool) -> GraphicsDirector:
	var director := GraphicsDirector.new()
	director.settings = GraphicsSettings.new()
	director.settings.advanced = advanced
	director.settings.quality = GraphicsCatalog.fitted(GraphicsCatalog.preset(&"high"), advanced)
	director.settings.display = DisplayChoices.new()
	director.settings.display.adaptive = adaptive
	director.governor = QualityGovernor.new()
	director.governor.set_process(false)
	director.sparks = SparkVfx.new()
	director.place = Scene.new()
	director.add_child(director.place)
	tree.root.add_child(director)
	(director.place as Scene).shown.clear()
	return director


func _dismiss(director: GraphicsDirector) -> void:
	director.governor.free()
	director.sparks._lights.free() # not its child before _ready
	director.sparks.free()
	director.settings.free()
	director.free()
