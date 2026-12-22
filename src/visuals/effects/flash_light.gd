class_name FlashLight
extends OmniLight3D
## A burst of light that dies down.


func _init(color := Color.WHITE, energy := 4.0, reach := 6.0, seconds := 0.35) -> void:
	light_color = color
	light_energy = energy
	omni_range = reach
	omni_attenuation = 1.4
	light_volumetric_fog_energy = 2.0
	tree_entered.connect(_fade.bind(seconds), CONNECT_ONE_SHOT)


func _fade(seconds: float) -> void:
	var tween := create_tween()
	tween.tween_property(self, "light_energy", 0.0, seconds).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(queue_free)
