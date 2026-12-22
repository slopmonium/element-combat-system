class_name WeaponBuilder
## What a figure holds. A weapon points along -Z from the grip, and its flat faces +Y. So it
## is swung along X, where a blade has its edges and a hammer its faces.

const WOOD := Color("5d3f33")
## Turns a shape built upward so that it lies across the weapon, the way it is swung.
const ACROSS := Basis(Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1))
## Turns a shape built upward so that it points along -Z.
const FORWARD := Basis(Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0))


static func add(body: SkinnedBody, look: FigureDefinition) -> void:
	var main := PartMesh.new()
	var off := PartMesh.new()
	match look.weapon:
		FigureDefinition.Weapon.GREATSWORD:
			_greatsword(main, look)
		FigureDefinition.Weapon.SHIELD:
			_mace(main, look)
			_shield(off, look)
		FigureDefinition.Weapon.CLAWS:
			_claws(main, look)
			_claws(off, look)
		FigureDefinition.Weapon.HAMMER:
			_hammer(main, look)
		FigureDefinition.Weapon.SPEAR:
			_spear(main, look)
		FigureDefinition.Weapon.TOME:
			_tome(off, look)
		FigureDefinition.Weapon.CLUB:
			_club(main, look)
		FigureDefinition.Weapon.STAFF:
			_staff(main, look)
		FigureDefinition.Weapon.MAUL:
			_maul(main, look)
	body.rigid(FigureRig.WEAPON, main)
	body.rigid(FigureRig.OFFHAND, off)


## Lays rows of distance, half-width and half-thickness out along -Z.
static func _along(part: PartMesh, rows: Array, color: Color, segments := 10) -> void:
	part.merge(PartMesh.new().loft(rows, color, segments), Transform3D(FORWARD, Vector3.ZERO))


## A blade with a ridge down the middle and flat, sharp faces.
static func _blade(part: PartMesh, rows: Array, color: Color) -> void:
	part.merge(PartMesh.new().loft(rows, color, 4).faceted(), Transform3D(FORWARD, Vector3.ZERO))


static func _grip(part: PartMesh, look: FigureDefinition, from: float, to: float, radius: float) -> void:
	_along(part, [[from, radius, radius], [to, radius, radius]], FigurePaint.cloth(look.under.darkened(0.2)))
	for turn in 4:
		var at := lerpf(from, to, (turn + 0.5) / 4.0)
		_along(part, [[at - 0.006, radius * 1.15, radius * 1.15], [at + 0.006, radius * 1.15, radius * 1.15]], FigurePaint.metal(look.trim))


static func _greatsword(part: PartMesh, look: FigureDefinition) -> void:
	var gold := FigurePaint.metal(look.trim)
	_grip(part, look, -0.16, 0.15, 0.016)
	part.ball(0.030, gold, Vector3(0, 0, 0.185), Vector3(1, 0.7, 1))
	part.ball(0.018, FigurePaint.glow(0.9), Vector3(0, 0.012, 0.185))
	for side: float in [-1.0, 1.0]:
		part.strand(Vector3(0, 0, -0.17), Vector3(0.14 * side, 0, -0.15), Vector3(0.20 * side, 0, -0.27), 0.026, gold, Vector3(0, 1, 0), 0.6, 0.2)
		part.strand(Vector3(0.02 * side, 0, -0.19), Vector3(0.09 * side, 0, -0.24), Vector3(0.075 * side, 0, -0.36), 0.020, gold, Vector3(0, 1, 0), 0.5)
	_blade(part, [[0.16, 0.046, 0.016], [0.34, 0.052, 0.015], [0.42, 0.062, 0.015], [1.05, 0.056, 0.012], [1.30, 0.046, 0.009], [1.46, 0.002, 0.002]], FigurePaint.metal(look.metal.lightened(0.15)))
	_blade(part, [[0.20, 0.014, 0.0205], [0.42, 0.017, 0.0195], [1.00, 0.013, 0.0165], [1.14, 0.001, 0.010]], FigurePaint.glow(0.75))
	part.ball(0.026, FigurePaint.glow(0.95), Vector3(0, 0, -0.18), Vector3(1, 1, 1))


static func _mace(part: PartMesh, look: FigureDefinition) -> void:
	_grip(part, look, -0.08, 0.10, 0.015)
	_along(part, [[0.10, 0.013, 0.013], [0.34, 0.013, 0.013]], FigurePaint.cloth(WOOD))
	_along(part, [[0.28, 0.024, 0.024], [0.33, 0.045, 0.045], [0.41, 0.045, 0.045], [0.46, 0.018, 0.018], [0.50, 0.002, 0.002]], FigurePaint.metal(look.trim))
	for flange in 6:
		var turn := Transform3D(Basis(Vector3.BACK, TAU * flange / 6.0), Vector3.ZERO)
		var fin := PartMesh.new().strand(Vector3(0.03, 0, -0.27), Vector3(0.12, 0, -0.35), Vector3(0.025, 0, -0.47), 0.012, FigurePaint.metal(look.metal), Vector3(1, 0, 0), 2.2, 0.4)
		part.merge(fin, turn)


## A tall hearth-shield. It faces -Z with its top toward +Y.
static func _shield(part: PartMesh, look: FigureDefinition) -> void:
	var plate := PartMesh.new()
	var gold := FigurePaint.metal(look.trim)
	plate.merge(_kite(0.27, 0.40, 0.030, FigurePaint.cloth(look.cloth.darkened(0.1))), Transform3D.IDENTITY)
	plate.merge(_kite(0.295, 0.43, 0.018, gold), Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.014)))
	plate.merge(_kite(0.19, 0.29, 0.040, FigurePaint.tint(0.85)), Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.004)))
	plate.ball(0.062, gold, Vector3(0, 0.03, -0.040), Vector3(1, 1, 0.55))
	plate.ball(0.034, FigurePaint.glow(0.9), Vector3(0, 0.03, -0.066), Vector3(1, 1, 0.6))
	for ray in 4:
		var angle := TAU * ray / 4.0 + PI / 4.0
		var out := Vector3(cos(angle), sin(angle), 0)
		plate.strand(out * 0.05 + Vector3(0, 0.03, -0.04), out * 0.12 + Vector3(0, 0.03, -0.055), out * 0.185 + Vector3(0, 0.03, -0.035), 0.014, gold, Vector3(0, 0, -1), 0.5)
	part.merge(plate, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.05, -0.07)))


static func _kite(wide: float, tall: float, thick: float, color: Color) -> PartMesh:
	var outline: PackedVector2Array = [Vector2(0, 1.0), Vector2(0.55, 0.93), Vector2(0.94, 0.68), Vector2(1.0, 0.20), Vector2(0.82, -0.36), Vector2(0.44, -0.82), Vector2(0, -1.12)]
	for index in range(outline.size() - 2, 0, -1):
		outline.append(outline[index] * Vector2(-1, 1))
	var part := PartMesh.new()
	var count := outline.size()
	for layer: Array in [[0.0, -thick * 1.5], [0.9, -thick * 0.55], [1.0, 0.0], [0.0, 0.0]]:
		for point in outline:
			part.vertices.append(Vector3(point.x * wide * layer[0], point.y * tall * layer[0], layer[1]))
			part.colors.append(color)
	for layer in 3:
		for index in count:
			var a := layer * count + index
			var b := layer * count + (index + 1) % count
			part.indices.append_array([a, b, a + count, b, b + count, a + count])
	part.normals.resize(part.vertices.size())
	return part.faceted()


static func _claws(part: PartMesh, look: FigureDefinition) -> void:
	part.loft([[-0.030, 0.050, 0.052], [0.0, 0.056, 0.058], [0.045, 0.050, 0.054]], FigurePaint.cloth(look.under.darkened(0.15)), 12)
	part.loft([[0.034, 0.055, 0.059], [0.052, 0.053, 0.057]], FigurePaint.metal(look.trim), 12)
	part.ball(0.017, FigurePaint.glow(0.9), Vector3(0, 0.058, -0.012))
	for index in 3:
		var x := (index - 1) * 0.034
		var claw := PartMesh.new().strand(Vector3(x, 0.022, -0.035), Vector3(x * 1.6, 0.085, -0.20), Vector3(x * 1.9, -0.015, -0.40), 0.018, FigurePaint.metal(look.metal.lightened(0.2)), Vector3(1, 0, 0), 1.5)
		part.merge(claw, Transform3D.IDENTITY)


static func _hammer(part: PartMesh, look: FigureDefinition) -> void:
	var dark := FigurePaint.metal(look.metal.darkened(0.35))
	var gold := FigurePaint.metal(look.trim)
	_along(part, [[-0.26, 0.016, 0.016], [0.84, 0.017, 0.017]], FigurePaint.cloth(WOOD))
	_grip(part, look, -0.14, 0.14, 0.021)
	_along(part, [[-0.31, 0.004, 0.004], [-0.28, 0.024, 0.024], [-0.24, 0.018, 0.018]], gold)
	var head := PartMesh.new()
	head.loft([[-0.225, 0.084, 0.084], [-0.205, 0.100, 0.100], [-0.10, 0.100, 0.100], [-0.075, 0.074, 0.074], [0.075, 0.074, 0.074], [0.10, 0.100, 0.100], [0.205, 0.100, 0.100], [0.225, 0.084, 0.084]], dark, 6)
	head.loft([[-0.226, 0.001, 0.001], [-0.226, 0.084, 0.084]], dark, 6)
	head.loft([[0.226, 0.084, 0.084], [0.226, 0.001, 0.001]], dark, 6)
	head = head.faceted()
	for end: float in [-1.0, 1.0]:
		head.loft([[0.112 * end - 0.010, 0.106, 0.106], [0.112 * end + 0.010, 0.106, 0.106]], gold, 6)
		head.loft([[0.180 * end - 0.006, 0.1035, 0.1035], [0.180 * end + 0.006, 0.1035, 0.1035]], FigurePaint.glow(0.8), 6)
	head.ball(0.050, FigurePaint.glow(0.95), Vector3.ZERO, Vector3(1.6, 0.9, 1.6))
	part.merge(head, Transform3D(ACROSS, Vector3(0, 0, -0.80)))
	_blade(part, [[0.88, 0.034, 0.020], [0.94, 0.026, 0.016], [1.04, 0.002, 0.002]], gold)


static func _spear(part: PartMesh, look: FigureDefinition) -> void:
	var gold := FigurePaint.metal(look.trim)
	_along(part, [[-0.62, 0.012, 0.012], [1.12, 0.013, 0.013]], FigurePaint.cloth(look.under.lerp(WOOD, 0.4)))
	_grip(part, look, -0.12, 0.12, 0.016)
	_blade(part, [[-0.80, 0.001, 0.001], [-0.70, 0.018, 0.010], [-0.60, 0.012, 0.012]], gold)
	_along(part, [[1.06, 0.016, 0.016], [1.09, 0.028, 0.022], [1.13, 0.018, 0.016]], gold)
	_blade(part, [[1.10, 0.012, 0.012], [1.20, 0.044, 0.014], [1.28, 0.034, 0.013], [1.52, 0.001, 0.002]], FigurePaint.metal(look.metal.lightened(0.15)))
	_blade(part, [[1.15, 0.006, 0.016], [1.22, 0.012, 0.017], [1.36, 0.001, 0.010]], FigurePaint.glow(0.85))
	for side: float in [-1.0, 1.0]:
		part.strand(Vector3(0.014 * side, 0, -1.11), Vector3(0.10 * side, 0, -1.09), Vector3(0.085 * side, 0, -1.25), 0.017, FigurePaint.metal(look.metal), Vector3(0, 1, 0), 0.5)
	# A pennant streaming back.
	part.strand(Vector3(0, -0.012, -1.05), Vector3(0.03, -0.10, -0.92), Vector3(-0.02, -0.17, -0.66), 0.046, FigurePaint.tint(0.95), Vector3(1, 0.2, 0), 0.14, 0.3)
	part.strand(Vector3(0, -0.012, -1.03), Vector3(-0.03, -0.06, -0.86), Vector3(0.02, -0.08, -0.60), 0.034, FigurePaint.tint(0.75), Vector3(1, 0.4, 0), 0.14, 0.3)


static func _tome(part: PartMesh, look: FigureDefinition) -> void:
	var gold := FigurePaint.metal(look.trim)
	var paper := FigurePaint.cloth(Color("f4ead2"))
	for side: float in [-1.0, 1.0]:
		var lean := Vector3(0, 0, 16 * side)
		part.box(Vector3(0.19, 0.014, 0.27), FigurePaint.tint(0.7), Vector3(0.095 * side, -0.052, -0.11), lean)
		for layer in 3:
			part.box(Vector3(0.166 - layer * 0.008, 0.010, 0.245), FigurePaint.cloth(paper.darkened(0.06 * (2 - layer))), Vector3(0.088 * side, -0.038 + layer * 0.010, -0.11), lean + Vector3(0, 0, 3 * side * layer))
		for corner: float in [-0.235, 0.015]:
			part.box(Vector3(0.036, 0.018, 0.036), gold, Vector3(0.172 * side, -0.030, corner), lean)
		for row in 4:
			part.box(Vector3(0.11 - 0.02 * (row % 2), 0.002, 0.007), FigurePaint.glow(0.65), Vector3(0.088 * side, -0.0095, -0.04 - row * 0.042), lean + Vector3(0, 0, 6 * side))
	part.strand(Vector3(0.0, -0.05, 0.02), Vector3(0.01, -0.10, 0.05), Vector3(0.0, -0.20, 0.05), 0.012, FigurePaint.tint(0.95), Vector3(0, 0, 1), 0.2, 0.8)


static func _club(part: PartMesh, look: FigureDefinition) -> void:
	_grip(part, look, -0.10, 0.14, 0.018)
	_along(part, [[0.12, 0.020, 0.020], [0.36, 0.036, 0.036], [0.60, 0.056, 0.056], [0.66, 0.050, 0.050], [0.69, 0.004, 0.004]], FigurePaint.cloth(WOOD), 8)
	_along(part, [[0.40, 0.044, 0.044], [0.43, 0.047, 0.047]], FigurePaint.metal(look.metal), 8)
	_along(part, [[0.55, 0.058, 0.058], [0.59, 0.061, 0.061]], FigurePaint.tint(0.8), 8)
	for spike in 6:
		var angle := TAU * spike / 6.0
		var out := Vector3(cos(angle), sin(angle), 0)
		var at := out * 0.046 + Vector3(0, 0, -0.50 if spike % 2 == 0 else -0.62)
		part.strand(at, at + out * 0.02, at + out * 0.052, 0.013, FigurePaint.metal(look.metal), Vector3(0, 0, -1), 1.0)


static func _staff(part: PartMesh, look: FigureDefinition) -> void:
	var gold := FigurePaint.metal(look.trim)
	_along(part, [[-1.00, 0.013, 0.013], [0.80, 0.015, 0.015]], FigurePaint.cloth(WOOD))
	_grip(part, look, -0.12, 0.12, 0.019)
	for prong in 4:
		var angle := TAU * prong / 4.0
		var out := Vector3(cos(angle), sin(angle), 0)
		part.strand(out * 0.014 + Vector3(0, 0, -0.76), out * 0.155 + Vector3(0, 0, -0.84), out * 0.030 + Vector3(0, 0, -1.08), 0.015, gold, out, 0.9)
	part.ball(0.060, FigurePaint.glow(0.95), Vector3(0, 0, -0.91))
	part.strand(Vector3(0, -0.02, -0.76), Vector3(0.02, -0.12, -0.72), Vector3(0, -0.26, -0.66), 0.026, FigurePaint.tint(0.8), Vector3(0, 0, 1), 0.15, 0.5)


static func _maul(part: PartMesh, look: FigureDefinition) -> void:
	var dark := FigurePaint.metal(look.metal.darkened(0.2))
	_along(part, [[-0.34, 0.020, 0.020], [0.92, 0.022, 0.022]], FigurePaint.cloth(WOOD))
	_grip(part, look, -0.16, 0.16, 0.026)
	var head := PartMesh.new()
	head.loft([[-0.26, 0.002, 0.002], [-0.26, 0.120, 0.120], [-0.235, 0.138, 0.138], [-0.13, 0.138, 0.138], [-0.11, 0.110, 0.110], [0.11, 0.110, 0.110], [0.13, 0.138, 0.138], [0.235, 0.138, 0.138], [0.26, 0.120, 0.120], [0.26, 0.002, 0.002]], dark, 8)
	head = head.faceted()
	head.loft([[-0.035, 0.117, 0.117], [0.035, 0.117, 0.117]], FigurePaint.tint(0.9), 8)
	for end: float in [-1.0, 1.0]:
		head.loft([[0.182 * end - 0.012, 0.143, 0.143], [0.182 * end + 0.012, 0.143, 0.143]], FigurePaint.metal(look.trim), 8)
	part.merge(head, Transform3D(ACROSS, Vector3(0, 0, -0.95)))
