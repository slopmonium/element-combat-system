class_name RegimeMood
extends Node
## Washes the world in the ruler's colour. Shaders read it as the globals regime_color and
## regime_strength, so scenery needs no wiring of its own.

const TRANSITION := 1.2

var _strength := 0.0


func _ready() -> void:
	_apply(0.0)


func show_ruler(ruler: Emblem.Id) -> void:
	var tween := create_tween().set_trans(Tween.TRANS_SINE)
	if ruler == Emblem.Id.NONE:
		tween.tween_method(_apply, _strength, 0.0, TRANSITION)
		return
	RenderingServer.global_shader_parameter_set(&"regime_color", EmblemCatalog.color_of(ruler))
	tween.tween_method(_apply, 0.0, 1.0, TRANSITION)


func _apply(strength: float) -> void:
	_strength = strength
	RenderingServer.global_shader_parameter_set(&"regime_strength", strength)
