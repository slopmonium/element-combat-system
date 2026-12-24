class_name GraphicsDirector
extends Node
## Hands the graphics settings to everything that draws, less whatever the governor had to
## give up.

const CAPTION := "Trying lighter pictures"
const COST := 130.0

@export var settings: GraphicsSettings
@export var governor: QualityGovernor
@export var sparks: SparkVfx

## Set before this enters the tree.
var place: Place


func _ready() -> void:
	if not place.is_node_ready():
		await place.ready
	settings.changed.connect(_start_over)
	governor.strained.connect(_show)
	_start_over()


## Draws one picture at every step of relief, for behind a loading screen. The first of a kind takes
## a browser long, even where it needs no new shader: many graphics drivers prepare everything
## again without multisampling. The desktop prepares such things in the background.
func rehearsal() -> Array[LoadingStep]:
	var result: Array[LoadingStep] = []
	if settings.advanced or not settings.display.adaptive:
		return result
	for step in range(1, QualityRelief.STEPS + 1):
		result.append(LoadingStep.new(CAPTION, _hand_out.bind(step), COST, true))
	result.append(LoadingStep.new(CAPTION, _hand_out.bind(0)))
	return result


func _start_over() -> void:
	Picture.show_display(settings.display)
	governor.restart(settings.display.adaptive, settings.display.frame_limit)
	_show(0)


func _show(relief: int) -> void:
	settings.relief = relief
	_hand_out(relief)


func _hand_out(relief: int) -> void:
	var quality := QualityRelief.eased(settings.quality, relief)
	Picture.show_quality(get_viewport(), quality)
	place.show_quality(quality, settings.advanced)
	sparks.detail = quality.effects
