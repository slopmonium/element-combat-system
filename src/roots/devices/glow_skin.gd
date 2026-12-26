class_name GlowSkin
extends RefCounted
## The surface of something in the Roots that shines, more or less.

const SECONDS := 0.35

var material := StandardMaterial3D.new()

var _tween: Tween


func _init(color: Color, strength := 0.0) -> void:
	material.specular_mode = BaseMaterial3D.SPECULAR_DISABLED # the same shader as the court's crests
	material.emission_enabled = true
	tint(color)
	material.emission_energy_multiplier = strength


func tint(color: Color) -> void:
	material.albedo_color = color.darkened(0.5)
	material.emission = color


func turn(strength: float, by: Node, seconds := SECONDS) -> void:
	if _tween:
		_tween.kill()
	if not by.is_inside_tree():
		material.emission_energy_multiplier = strength
		return
	_tween = by.create_tween()
	_tween.tween_property(material, "emission_energy_multiplier", strength, seconds)
