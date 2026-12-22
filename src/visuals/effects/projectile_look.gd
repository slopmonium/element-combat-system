class_name ProjectileLook
extends MeshInstance3D
## A glowing bolt in the shooter's colour.


func _init(projectile: Projectile) -> void:
	var color := EmblemCatalog.color_of(projectile.owner_combatant.emblem)
	var bolt := SphereMesh.new()
	bolt.radius = projectile.definition.size * 0.8
	bolt.height = bolt.radius * 2.0
	bolt.radial_segments = 10
	bolt.rings = 5
	mesh = bolt
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color.lightened(0.45)
	material.next_pass = _halo(color)
	material_override = material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func _halo(color: Color) -> StandardMaterial3D:
	var halo := StandardMaterial3D.new()
	halo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	halo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	halo.albedo_color = Color(color, 0.45)
	halo.grow = true
	halo.grow_amount = 0.09
	return halo
