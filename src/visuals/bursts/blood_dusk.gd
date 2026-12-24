class_name BloodDusk
extends GroundWash
## Sinks the light to a blood-red dusk that rolls out over the ground from one spot, and is drawn
## in again.

const WASH := preload("res://assets/shaders/screen/blood_dusk.gdshader")


func _init() -> void:
	super(paint())


static func paint() -> ShaderMaterial:
	return paint_of(WASH)


## How many metres it has come from [param middle], how strong it is, and how hard a blow presses
## the picture together, both from 0 to 1.
func show_moment(middle: Vector3, reach: float, strength: float, shock: float) -> void:
	_show(reach > 0.0 and strength > 0.0)
	wash.set_shader_parameter(&"middle", middle)
	wash.set_shader_parameter(&"reach", reach)
	wash.set_shader_parameter(&"strength", strength)
	wash.set_shader_parameter(&"shock", shock)
