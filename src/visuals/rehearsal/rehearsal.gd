class_name Rehearsal
## Draws things ahead of time, one per picture. Whatever is drawn for the first time makes
## the graphics driver prepare its shader, which would otherwise happen in the middle of a
## fight.

const CAPTION := "Rehearsing the blows"
const COST := 110.0
const AHEAD := Vector3(0, 0, -3)
const TINY := 0.01


## [param stage] is what they are put in front of. They are gone afterwards.
static func steps(stage: Node3D, samples: Array[GeometryInstance3D]) -> Array[LoadingStep]:
	var result: Array[LoadingStep] = []
	for sample in samples:
		result.append(LoadingStep.new(CAPTION, _show.bind(stage, sample), COST, true))
	# Particles take flight one picture after they are shown.
	result.append(LoadingStep.new(CAPTION, func() -> void: pass, 1.0, true))
	result.append(LoadingStep.new(CAPTION, func() -> void:
		for sample in samples:
			if is_instance_valid(sample): # bursts remove themselves
				sample.queue_free()))
	return result


## The same for what is laid over the finished picture. A dot of it is enough.
static func overlay_steps(stage: Node, materials: Array[Material]) -> Array[LoadingStep]:
	var shown: Array[Node] = []
	var result: Array[LoadingStep] = []
	for material in materials:
		result.append(LoadingStep.new(CAPTION, func() -> void: shown.append(_lay_over(stage, material)), COST, true))
	result.append(LoadingStep.new(CAPTION, func() -> void:
		for layer in shown:
			layer.queue_free()))
	return result


## The same for what a [FigureMask] draws, which goes without sun and haze. [param figure] is asked
## for one when its turn comes.
static func mask_steps(stage: Node, figure: Callable) -> Array[LoadingStep]:
	var masks: Array[FigureMask] = []
	return [
		LoadingStep.new(CAPTION, func() -> void:
			masks.append(FigureMask.new(figure.call() as Node))
			stage.add_child(masks[0]), COST, true),
		LoadingStep.new(CAPTION, func() -> void: masks[0].queue_free()),
	]


static func _lay_over(stage: Node, material: Material) -> CanvasLayer:
	var dot := ColorRect.new()
	dot.size = Vector2.ONE * 2.0
	dot.material = material
	var layer := CanvasLayer.new()
	layer.layer = 0
	layer.add_child(dot)
	stage.add_child(layer)
	return layer


static func _show(stage: Node3D, sample: GeometryInstance3D) -> void:
	sample.position = AHEAD
	sample.scale = Vector3.ONE * TINY
	stage.add_child(sample)
	RenderingServer.instance_set_ignore_culling(sample.get_instance(), true)
