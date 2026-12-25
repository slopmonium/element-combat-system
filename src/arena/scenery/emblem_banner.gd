class_name EmblemBanner
extends Banner
## A banner that flies an emblem in its colour.

const WOVEN := preload("res://assets/shaders/world/cloth.gdshader")

## Its parameter "glow" is how much it shines by itself.
var cloth := WorldMaterial.of(WOVEN)


func _init(emblem: Emblem.Id, size: Vector2, wall_gap: float) -> void:
	cloth.set_shader_parameter(&"color", EmblemCatalog.color_of(emblem).darkened(0.22))
	cloth.set_shader_parameter(&"emblem", EmblemGlyph.texture(emblem))
	cloth.set_shader_parameter(&"aspect", size.y / size.x)
	cloth.set_shader_parameter(&"phase", emblem * 1.7)
	cloth.set_shader_parameter(&"glow", 0.0)
	cloth.set_shader_parameter(&"wave", 0.25)
	super(size, cloth, wall_gap)
