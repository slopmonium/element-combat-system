class_name FigureBuilder
## Dresses a rig according to a FigureDefinition.


static func build(look: FigureDefinition, tint: Color) -> FigureRig:
	var rig := FigureRig.new(look.bulk)
	var material := ToonMaterial.outlined()
	_add_legs(rig, look, material)
	_add_torso(rig, look, tint, material)
	_add_arms(rig, look, tint, material)
	_add_head(rig, look, tint, material)
	WeaponBuilder.equip(rig, look, tint, material)
	rig.scale = Vector3.ONE * look.size
	return rig


static func _add_legs(rig: FigureRig, look: FigureDefinition, material: Material) -> void:
	var width := 0.085 * look.bulk
	for joint: StringName in [FigureRig.LEG_L, FigureRig.LEG_R]:
		rig.attach(joint, PartMesh.new().limb(width, 0.5, look.under, Vector3(0, -0.2, 0)), material)
	for joint: StringName in [FigureRig.SHIN_L, FigureRig.SHIN_R]:
		var shin := PartMesh.new()
		shin.limb(width * 0.9, 0.4, look.under, Vector3(0, -0.16, 0))
		shin.cone(width * 1.15, width * 1.0, 0.24, look.under.darkened(0.35), Vector3(0, -0.26, 0))
		shin.ball(width * 1.1, look.under.darkened(0.35), Vector3(0, -0.375, -0.05), Vector3(0.95, 0.5, 1.7))
		rig.attach(joint, shin, material)


static func _add_torso(rig: FigureRig, look: FigureDefinition, tint: Color, material: Material) -> void:
	var wide := look.bulk
	var torso := PartMesh.new()
	torso.cone(0.2 * wide, 0.15 * wide, 0.42, look.cloth, Vector3(0, 0.24, 0), Vector3.ZERO, Vector3(1, 1, 0.72))
	torso.ball(0.2 * wide, look.cloth, Vector3(0, 0.44, 0), Vector3(1.05, 0.45, 0.75))
	torso.cone(0.165 * wide, 0.165 * wide, 0.06, tint, Vector3(0, 0.06, 0), Vector3.ZERO, Vector3(1.02, 1, 0.76))
	torso.limb(0.06, 0.16, look.skin, Vector3(0, 0.5, 0))
	match look.outfit:
		FigureDefinition.Outfit.COAT:
			torso.box(Vector3(0.05, 0.4, 0.03), tint, Vector3(-0.07 * wide, 0.26, -0.135 * wide))
			torso.box(Vector3(0.05, 0.4, 0.03), tint, Vector3(0.07 * wide, 0.26, -0.135 * wide))
			torso.cone(0.13 * wide, 0.17 * wide, 0.12, look.cloth.darkened(0.2), Vector3(0, 0.5, 0.01))
		FigureDefinition.Outfit.ROBE:
			torso.cone(0.1 * wide, 0.25 * wide, 0.2, tint, Vector3(0, 0.44, 0), Vector3.ZERO, Vector3(1, 1, 0.8))
		FigureDefinition.Outfit.PLATE:
			torso.ball(0.19 * wide, look.metal, Vector3(0, 0.3, -0.05), Vector3(1.0, 0.95, 0.7))
			torso.box(Vector3(0.05, 0.3, 0.02), tint, Vector3(0, 0.3, -0.185 * wide))
	if look.cape:
		torso.cone(0.19 * wide, 0.34 * wide, 0.92, tint.darkened(0.35), Vector3(0, 0.0, 0.2 * wide), Vector3(-9, 0, 0), Vector3(1, 1, 0.16))
		torso.box(Vector3(0.42 * wide, 0.1, 0.1), tint, Vector3(0, 0.46, 0.1))
	rig.attach(FigureRig.TORSO, torso, material)
	_add_skirt(rig, look, tint, material)


static func _add_skirt(rig: FigureRig, look: FigureDefinition, tint: Color, material: Material) -> void:
	var wide := look.bulk
	var skirt := PartMesh.new()
	match look.outfit:
		FigureDefinition.Outfit.TUNIC:
			skirt.cone(0.15 * wide, 0.21 * wide, 0.22, look.cloth, Vector3(0, -0.06, 0), Vector3.ZERO, Vector3(1, 1, 0.8))
		FigureDefinition.Outfit.COAT:
			skirt.cone(0.155 * wide, 0.27 * wide, 0.46, look.cloth, Vector3(0, -0.18, 0.02), Vector3.ZERO, Vector3(1, 1, 0.85))
			skirt.cone(0.27 * wide, 0.275 * wide, 0.04, tint, Vector3(0, -0.41, 0.02), Vector3.ZERO, Vector3(1, 1, 0.85))
		FigureDefinition.Outfit.ROBE:
			skirt.cone(0.15 * wide, 0.32 * wide, 0.68, look.cloth, Vector3(0, -0.3, 0), Vector3.ZERO, Vector3(1, 1, 0.9))
			skirt.cone(0.32 * wide, 0.33 * wide, 0.05, tint, Vector3(0, -0.63, 0), Vector3.ZERO, Vector3(1, 1, 0.9))
		FigureDefinition.Outfit.PLATE:
			skirt.cone(0.17 * wide, 0.24 * wide, 0.2, look.metal.darkened(0.25), Vector3(0, -0.05, 0), Vector3.ZERO, Vector3(1, 1, 0.8))
			skirt.box(Vector3(0.16, 0.42, 0.03), tint, Vector3(0, -0.2, -0.17 * wide), Vector3(-4, 0, 0))
	rig.attach(FigureRig.HIPS, skirt, material)


static func _add_arms(rig: FigureRig, look: FigureDefinition, tint: Color, material: Material) -> void:
	var width := 0.062 * look.bulk
	for joint: StringName in [FigureRig.ARM_L, FigureRig.ARM_R]:
		var upper := PartMesh.new().limb(width, 0.36, look.cloth, Vector3(0, -0.14, 0))
		if look.outfit == FigureDefinition.Outfit.PLATE:
			upper.ball(0.115 * look.bulk, look.metal, Vector3(0, 0.01, 0), Vector3(1, 0.85, 1))
		rig.attach(joint, upper, material)
	for joint: StringName in [FigureRig.FORE_L, FigureRig.FORE_R]:
		var fore := PartMesh.new()
		fore.limb(width * 0.9, 0.32, look.cloth.darkened(0.12), Vector3(0, -0.12, 0))
		fore.cone(width * 1.15, width * 1.05, 0.07, tint, Vector3(0, -0.2, 0))
		fore.ball(width * 1.15, look.skin, Vector3(0, -FigureRig.FOREARM, 0))
		rig.attach(joint, fore, material)


static func _add_head(rig: FigureRig, look: FigureDefinition, tint: Color, material: Material) -> void:
	var head := PartMesh.new()
	var center := Vector3(0, 0.17, 0)
	head.ball(0.185, look.skin, center, Vector3(0.95, 1.05, 0.98))
	if look.masked:
		head.ball(0.19, look.metal, center + Vector3(0, -0.01, -0.02), Vector3(0.9, 0.98, 0.98))
		head.box(Vector3(0.2, 0.035, 0.03), tint.lightened(0.3), center + Vector3(0, 0.02, -0.19))
	else:
		for side: float in [-1.0, 1.0]:
			head.ball(0.026, Color("221c22"), center + Vector3(0.068 * side, 0.0, -0.17), Vector3(0.8, 1.5, 0.5))
	_add_hair(head, look, tint, center)
	rig.attach(FigureRig.HEAD, head, material)


static func _add_hair(head: PartMesh, look: FigureDefinition, tint: Color, center: Vector3) -> void:
	var color := look.hair_color
	if look.hair in [FigureDefinition.Hair.SHORT, FigureDefinition.Hair.LONG, FigureDefinition.Hair.BUN, FigureDefinition.Hair.WILD]:
		head.ball(0.2, color, center + Vector3(0, 0.055, 0.035), Vector3(1.0, 0.95, 1.0))
		head.box(Vector3(0.26, 0.07, 0.06), color, center + Vector3(0.02, 0.115, -0.155), Vector3(14, 0, -7))
	match look.hair:
		FigureDefinition.Hair.LONG:
			head.limb(0.12, 0.55, color, center + Vector3(0, -0.12, 0.13), Vector3(-6, 0, 0))
			for side: float in [-1.0, 1.0]:
				head.limb(0.035, 0.3, color, center + Vector3(0.165 * side, -0.06, -0.07))
		FigureDefinition.Hair.BUN:
			head.ball(0.1, color, center + Vector3(0, 0.2, 0.13))
			head.cone(0.012, 0.012, 0.34, tint, center + Vector3(0, 0.2, 0.13), Vector3(0, 0, 65))
		FigureDefinition.Hair.WILD:
			for spike: Vector3 in [Vector3(0, 0.2, 0.06), Vector3(-0.12, 0.17, 0.05), Vector3(0.12, 0.17, 0.05), Vector3(-0.1, 0.08, 0.17), Vector3(0.1, 0.08, 0.17), Vector3(0, 0.12, 0.18)]:
				var lean := Vector3(rad_to_deg(atan2(spike.z, spike.y)), 0, -rad_to_deg(atan2(spike.x, spike.y)) * 0.8)
				head.cone(0.0, 0.075, 0.22, color, center + spike, lean)
		FigureDefinition.Hair.HOOD:
			head.ball(0.23, look.cloth, center + Vector3(0, 0.035, 0.05), Vector3(1.0, 1.05, 0.95))
			head.cone(0.0, 0.12, 0.26, look.cloth, center + Vector3(0, 0.16, 0.2), Vector3(70, 0, 0))
		FigureDefinition.Hair.HELM:
			head.ball(0.215, look.metal, center + Vector3(0, 0.05, 0.015), Vector3(1, 0.98, 1))
			head.box(Vector3(0.035, 0.12, 0.38), tint, center + Vector3(0, 0.25, 0.02))
