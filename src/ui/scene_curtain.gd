class_name SceneCurtain
extends Node
## Takes the interface out of the picture while the camera plays a scene. The parts only turn
## clear: hiding them would make touch controls let go of the fingers that hold them.

const FADE_SPEED := 6.0

@export var parts: Array[Control] = []

var scenes: SceneCamera

var _shown := 1.0


func _process(delta: float) -> void:
	var wanted := 0.0 if scenes.is_playing() else 1.0
	if _shown == wanted:
		return
	_shown = move_toward(_shown, wanted, delta * FADE_SPEED)
	for part in parts:
		part.modulate.a = _shown
