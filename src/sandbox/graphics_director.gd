class_name GraphicsDirector
extends Node
## Hands the graphics settings to everything that draws, less whatever the governor had to
## give up.

@export var settings: GraphicsSettings
@export var governor: QualityGovernor
@export var arena: Arena
@export var sparks: SparkVfx


func _ready() -> void:
	settings.changed.connect(_start_over)
	governor.strained.connect(_show)
	_start_over()


func _start_over() -> void:
	Picture.show_display(settings.display)
	governor.restart(settings.display.adaptive, settings.display.frame_limit)
	_show(0)


func _show(relief: int) -> void:
	settings.relief = relief
	var quality := QualityRelief.eased(settings.quality, relief)
	Picture.show_quality(get_viewport(), quality)
	arena.show_quality(quality, settings.advanced)
	sparks.detail = quality.effects
