class_name WeaponBuilder
## Puts a weapon in a rig's hands. A weapon points along -Z from the grip.


static func equip(rig: FigureRig, look: FigureDefinition, tint: Color, material: Material) -> void:
	var main := PartMesh.new()
	var off := PartMesh.new()
	var wood := Color("6b4a35")
	match look.weapon:
		FigureDefinition.Weapon.GREATSWORD:
			_pole(main, 0.022, 0.34, look.under, 0.02)
			main.box(Vector3(0.34, 0.05, 0.05), tint, Vector3(0, 0, -0.17))
			main.box(Vector3(0.12, 0.03, 1.05), look.metal, Vector3(0, 0, -0.72))
			main.wedge(Vector3(0.12, 0.2, 0.03), look.metal, Vector3(0, 0, -1.34), Vector3(-90, 0, 0))
		FigureDefinition.Weapon.SHIELD:
			_pole(main, 0.024, 0.2, wood, 0.0)
			main.ball(0.09, look.metal, Vector3(0, 0, -0.32))
			main.cone(0.03, 0.03, 0.3, wood, Vector3(0, 0, -0.16), Vector3(90, 0, 0))
			off.cone(0.36, 0.36, 0.05, look.cloth, Vector3(-0.08, 0.06, 0), Vector3(0, 0, 90))
			off.cone(0.38, 0.38, 0.03, tint, Vector3(-0.065, 0.06, 0), Vector3(0, 0, 90))
			off.ball(0.1, look.metal, Vector3(-0.12, 0.06, 0), Vector3(0.6, 1, 1))
		FigureDefinition.Weapon.CLAWS:
			_claws(main, look, tint)
			_claws(off, look, tint)
		FigureDefinition.Weapon.HAMMER:
			_pole(main, 0.022, 0.95, wood, -0.3)
			main.box(Vector3(0.2, 0.36, 0.2), look.metal.darkened(0.3), Vector3(0, 0, -0.8))
			main.box(Vector3(0.22, 0.06, 0.22), tint, Vector3(0, 0.12, -0.8))
			main.box(Vector3(0.22, 0.06, 0.22), tint, Vector3(0, -0.12, -0.8))
		FigureDefinition.Weapon.SPEAR:
			_pole(main, 0.018, 1.8, wood, -0.35)
			main.cone(0.0, 0.06, 0.34, look.metal, Vector3(0, 0, -1.4), Vector3(-90, 0, 0), Vector3(1, 1, 0.4))
			main.cone(0.045, 0.045, 0.08, tint, Vector3(0, 0, -1.2), Vector3(90, 0, 0))
			main.wedge(Vector3(0.2, 0.34, 0.015), tint, Vector3(0, -0.12, -1.05), Vector3(180, 90, 0))
		FigureDefinition.Weapon.TOME:
			for side: float in [-1.0, 1.0]:
				off.box(Vector3(0.2, 0.03, 0.28), tint, Vector3(0.1 * side, -0.05, -0.1), Vector3(0, 0, 14 * side))
				off.box(Vector3(0.17, 0.035, 0.25), Color("f1e7d0"), Vector3(0.09 * side, -0.025, -0.1), Vector3(0, 0, 14 * side))
		FigureDefinition.Weapon.CLUB:
			_pole(main, 0.026, 0.4, wood, -0.05)
			main.cone(0.085, 0.045, 0.5, wood.darkened(0.2), Vector3(0, 0, -0.48), Vector3(-90, 0, 0))
			main.cone(0.09, 0.09, 0.05, tint, Vector3(0, 0, -0.62), Vector3(90, 0, 0))
		FigureDefinition.Weapon.STAFF:
			_pole(main, 0.02, 1.5, wood, -0.2)
			main.ball(0.11, tint.lightened(0.25), Vector3(0, 0, -1.02))
			main.cone(0.13, 0.03, 0.12, look.metal, Vector3(0, 0, -0.93), Vector3(-90, 0, 0))
		FigureDefinition.Weapon.MAUL:
			_pole(main, 0.03, 1.1, wood, -0.3)
			main.cone(0.17, 0.17, 0.5, look.metal.darkened(0.2), Vector3(0, 0, -0.95))
			main.cone(0.18, 0.18, 0.07, tint, Vector3(0, 0.17, -0.95))
			main.cone(0.18, 0.18, 0.07, tint, Vector3(0, -0.17, -0.95))
	rig.attach(FigureRig.WEAPON, main, material)
	rig.attach(FigureRig.OFFHAND, off, material)


static func _pole(part: PartMesh, radius: float, length: float, color: Color, centre_z: float) -> void:
	part.cone(radius, radius, length, color, Vector3(0, 0, centre_z), Vector3(90, 0, 0))


static func _claws(part: PartMesh, look: FigureDefinition, tint: Color) -> void:
	part.box(Vector3(0.15, 0.09, 0.08), tint, Vector3(0, 0, -0.03))
	for x: float in [-0.05, 0.0, 0.05]:
		part.cone(0.0, 0.02, 0.36, look.metal, Vector3(x, 0, -0.24), Vector3(-90, 0, 0))
