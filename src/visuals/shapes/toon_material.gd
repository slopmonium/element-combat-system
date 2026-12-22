class_name ToonMaterial
## The shared look of everything built from parts.

const OUTLINE := Color("1a161e")

static var _outlined: Dictionary[float, StandardMaterial3D] = {}


static func outlined(width := 0.014) -> StandardMaterial3D:
	if not _outlined.has(width):
		var material := plain()
		material.next_pass = _outline(width)
		_outlined[width] = material
	return _outlined[width]


static func plain() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	material.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	material.roughness = 0.6
	return material


static func _outline(width: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = OUTLINE
	material.cull_mode = BaseMaterial3D.CULL_FRONT
	material.grow = true
	material.grow_amount = width
	return material
