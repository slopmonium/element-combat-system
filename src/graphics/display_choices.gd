class_name DisplayChoices
extends Resource
## How the picture reaches the screen. Presets leave these alone.

@export var fullscreen := false
@export var vsync := true
## Frames a second, or 0 for no limit.
@export var frame_limit := 0
## Lets the QualityGovernor give up detail when frames run slow.
@export var adaptive := true
@export var show_frame_rate := false
## Films ultimates from close by. Some people feel sick when the view moves by itself.
@export var burst_camera := true
