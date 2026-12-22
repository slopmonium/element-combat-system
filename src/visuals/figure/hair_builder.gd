class_name HairBuilder
## Hair in locks, or the hood or helm that hides it. Built around the chin, like the head.

const CROWN := Vector3(0.0, 0.238, 0.012)


static func add(body: SkinnedBody, look: FigureDefinition) -> void:
	match look.hair:
		FigureDefinition.Hair.SHORT:
			body.rigid(FigureRig.HEAD, _placed(_short(look)))
		FigureDefinition.Hair.LONG:
			body.rigid(FigureRig.HEAD, _placed(_fringe(look, 9, 0.105, 0.35)))
			_hang(body, look, _curtain(look))
		FigureDefinition.Hair.BUN:
			body.rigid(FigureRig.HEAD, _placed(_bun(look)))
			_hang(body, look, _ribbons())
		FigureDefinition.Hair.WILD:
			body.rigid(FigureRig.HEAD, _placed(_wild(look)))
			_hang(body, look, _mane(look))
		FigureDefinition.Hair.HOOD:
			if not look.masked:
				body.rigid(FigureRig.HEAD, _placed(_fringe(look, 8, 0.11, -0.5)))
			body.rigid(FigureRig.HEAD, _placed(_hood(look)))
		FigureDefinition.Hair.HELM:
			body.rigid(FigureRig.HEAD, _placed(_helm(look)))
			_hang(body, look, _plume())


static func _placed(part: PartMesh) -> PartMesh:
	return PartMesh.new().merge(part, HeadBuilder.CHIN)


static func _hang(body: SkinnedBody, look: FigureDefinition, part: PartMesh) -> void:
	body.swinging(SwayPlan.find(look, SwayPlan.HAIR), _placed(part))


## A lock's own shade: neighbours differ a little, so the hair has depth.
static func _shade(look: FigureDefinition, index: int) -> Color:
	var step := float((index * 7) % 5) / 4.0
	return FigurePaint.hair(look.hair_color.darkened(0.16 * (1.0 - step)).lightened(0.07 * step))


## A point on the skull, by degrees around from the front and height above the chin.
static func _on_skull(degrees: float, height: float, out := 0.0) -> Vector3:
	var angle := deg_to_rad(degrees)
	var up := clampf((height - 0.11) / 0.128, -1.0, 1.0)
	var round := sqrt(maxf(1.0 - up * up, 0.0)) if up > 0.0 else 1.0
	return Vector3(sin(angle) * (0.094 * round + out), height, 0.006 - cos(angle) * (0.104 * round + out))


## Covers the scalp behind the hairline.
static func _cap(part: PartMesh, look: FigureDefinition, low := 0.045) -> void:
	var color := FigurePaint.hair(look.hair_color.darkened(0.12))
	part.loft([[0.150, 0.0935, 0.104, 0.010], [0.180, 0.088, 0.098, 0.010], [0.208, 0.070, 0.079, 0.010], [0.230, 0.042, 0.048, 0.010], [0.242, 0.002, 0.002, 0.010]], color, 18)
	part.loft([[low, 0.070, 0.058, 0.040], [0.07, 0.086, 0.074, 0.034], [0.11, 0.096, 0.086, 0.028], [0.155, 0.095, 0.092, 0.020]], color, 18)


## Locks over the forehead, leaving the eyes clear. [param part_at] is where the hair parts,
## from -1 on the figure's left to 1.
static func _fringe(look: FigureDefinition, count: int, low: float, part_at: float) -> PartMesh:
	var part := PartMesh.new()
	_cap(part, look)
	for index in count:
		var across := lerpf(-1.0, 1.0, float(index) / (count - 1))
		var degrees := across * 74.0
		var sweep := signf(across - part_at + 0.001) * lerpf(10.0, 4.0, absf(across))
		var tip := low + 0.030 * pow(1.0 - absf(across), 2.0) + 0.010 * ((index * 3) % 4) / 3.0 - 0.035 * smoothstep(0.7, 1.0, absf(across))
		var root := Vector3(part_at * 0.018, 0, 0) + _on_skull(degrees * 0.45, 0.222, 0.010)
		part.strand(root, _on_skull(degrees + sweep * 0.3, 0.205, 0.040), _on_skull(degrees + sweep, tip, 0.012), 0.0265, _shade(look, index), _on_skull(degrees, 0.15) - Vector3(0, 0.11, 0), 0.42)
	return part


## Locks framing the face, down to [param low].
static func _sidelocks(part: PartMesh, look: FigureDefinition, low: float, width := 0.019) -> void:
	for side: float in [-1.0, 1.0]:
		part.strand(_on_skull(58.0 * side, 0.195, 0.010), _on_skull(72.0 * side, (0.195 + low) * 0.62, 0.030), _on_skull(56.0 * side, low, 0.004), width, _shade(look, 3), Vector3(side, 0, -0.5), 0.45)
		part.strand(_on_skull(76.0 * side, 0.18, 0.008), _on_skull(90.0 * side, (0.18 + low) * 0.6, 0.026), _on_skull(80.0 * side, low + 0.03, 0.006), width, _shade(look, 1), Vector3(side, 0, 0), 0.45)


static func _short(look: FigureDefinition) -> PartMesh:
	var part := _fringe(look, 8, 0.112, 0.5)
	_sidelocks(part, look, 0.050, 0.021)
	for ring in 3:
		for index in 7:
			var degrees := lerpf(92.0, 268.0, (index + 0.5 * (ring % 2)) / 6.5)
			var high := 0.232 - ring * 0.038
			var low := 0.118 - ring * 0.050
			part.strand(_on_skull(degrees, high, 0.004), _on_skull(degrees, (high + low) * 0.55, 0.062), _on_skull(degrees + 7.0, low, 0.030 - ring * 0.008), 0.034, _shade(look, index + ring), _on_skull(degrees, 0.11) - Vector3(0, 0.11, 0), 0.45)
	# One streak in the emblem's colour.
	part.strand(_on_skull(-22.0, 0.222, 0.014), _on_skull(-40.0, 0.205, 0.046), _on_skull(-52.0, 0.095, 0.016), 0.017, FigurePaint.tint(0.95), Vector3(-0.6, 0, -1), 0.5)
	return part


static func _curtain(look: FigureDefinition) -> PartMesh:
	var part := PartMesh.new()
	_sidelocks(part, look, -0.02)
	for layer in 2:
		for index in 9:
			var degrees := lerpf(88.0, 272.0, (index + 0.5 * layer) / 8.5)
			var out := _on_skull(degrees, 0.11) - Vector3(0, 0.11, 0)
			var low := -0.40 + 0.10 * absf(degrees - 180.0) / 90.0 + 0.03 * (index % 3) + 0.10 * layer
			var tip := Vector3(out.x * 0.95, low, 0.075 + out.z * 0.35)
			part.strand(_on_skull(degrees, 0.215 - layer * 0.02, 0.004 + layer * 0.004), _on_skull(degrees, 0.03, 0.050 + layer * 0.006), tip, 0.040, _shade(look, index + layer * 3), out, 0.36, 0.12)
	return part


static func _bun(look: FigureDefinition) -> PartMesh:
	var part := _fringe(look, 7, 0.118, -0.45)
	_sidelocks(part, look, 0.0, 0.013)
	var knot := Vector3(0, 0.205, 0.118)
	for index in 10:
		var degrees := lerpf(80.0, 280.0, index / 9.0)
		part.strand(_on_skull(degrees, 0.06 + 0.05 * absf(cos(deg_to_rad(degrees))), 0.004), _on_skull(degrees, 0.16, 0.022), knot, 0.030, _shade(look, index), _on_skull(degrees, 0.11) - Vector3(0, 0.11, 0), 0.42, 0.5)
	part.ball(0.046, _shade(look, 0), knot + Vector3(0, 0.012, 0.022))
	for index in 5:
		var turn := Basis(Vector3(0, 0.4, 1).normalized(), TAU * index / 5.0)
		var reach := turn * Vector3(0.036, 0, 0)
		part.strand(knot + reach + Vector3(0, 0.004, 0.01), knot + turn * Vector3(0.062, 0.05, 0) + Vector3(0, 0.014, 0.034), knot + turn * Vector3(-0.012, 0.052, 0) + Vector3(0, 0.014, 0.040), 0.025, _shade(look, index + 1), Vector3(0, 0.4, 1), 0.7, 0.4)
	part.sweep([knot + Vector3(-0.11, -0.022, 0.02), knot + Vector3(0.115, 0.060, 0.02)], [0.0045, 0.0045], FigurePaint.metal(look.trim), Vector3.BACK, 1.0, 6)
	part.ball(0.013, FigurePaint.glow(0.9), knot + Vector3(0.118, 0.062, 0.02))
	part.ball(0.009, FigurePaint.metal(look.trim), knot + Vector3(-0.112, -0.023, 0.02))
	return part


static func _ribbons() -> PartMesh:
	var part := PartMesh.new()
	for side: float in [-1.0, 1.0]:
		part.strand(Vector3(0.012 * side, 0.18, 0.135), Vector3(0.05 * side, 0.05, 0.19), Vector3(0.036 * side, -0.16 - 0.04 * side, 0.15), 0.016, FigurePaint.tint(0.85), Vector3(0, 0, 1), 0.18, 0.5)
	return part


static func _wild(look: FigureDefinition) -> PartMesh:
	var part := _fringe(look, 9, 0.108, 0.2)
	_sidelocks(part, look, 0.012, 0.022)
	for ring in 4:
		for index in 7:
			var degrees := lerpf(70.0, 290.0, (index + 0.5 * (ring % 2)) / 6.5)
			var high := 0.236 - ring * 0.034
			var out := (_on_skull(degrees, 0.11) - Vector3(0, 0.11, 0)).normalized()
			var tip := _on_skull(degrees, high - 0.012, 0.0) + out * (0.105 + 0.02 * ((index + ring) % 3)) + Vector3(0, 0.050 - ring * 0.036, 0.018)
			part.strand(_on_skull(degrees, high, -0.006), _on_skull(degrees, high + 0.012, 0.060), tip, 0.033, _shade(look, index + ring), out + Vector3(0, 0.5, 0), 0.5)
	for index in 5:
		var across := (index - 2.0) * 0.034
		part.strand(CROWN + Vector3(across, -0.01, -0.02), CROWN + Vector3(across * 1.3, 0.036, -0.004), CROWN + Vector3(across * 1.9, 0.052 - absf(across) * 0.3, 0.074), 0.027, _shade(look, index), Vector3(0, 1, 0), 0.55)
	return part


## A tied tail of hair.
static func _mane(look: FigureDefinition) -> PartMesh:
	var part := PartMesh.new()
	part.loft([[0.030, 0.020, 0.020, 0.118], [0.056, 0.024, 0.024, 0.116]], FigurePaint.metal(look.trim), 10)
	for index in 6:
		var turn := TAU * index / 6.0
		var out := Vector3(cos(turn), 0, sin(turn))
		part.strand(Vector3(0, 0.05, 0.115) + out * 0.010, Vector3(0, -0.10, 0.185) + out * 0.045, Vector3(0, -0.34 - 0.03 * (index % 3), 0.13) + out * 0.022, 0.026, _shade(look, index), out, 0.6)
	return part


static func _hood(look: FigureDefinition) -> PartMesh:
	var part := PartMesh.new()
	var outside := FigurePaint.cloth(look.cloth.darkened(0.08))
	var inside := FigurePaint.cloth(look.under.darkened(0.2))
	var rows := [
		[-0.045, 0.098, 0.080, 0.018], [0.0, 0.104, 0.098, 0.018], [0.06, 0.116, 0.122, 0.018], [0.12, 0.122, 0.134, 0.018],
		[0.18, 0.112, 0.128, 0.022], [0.225, 0.086, 0.106, 0.030], [0.258, 0.050, 0.074, 0.042], [0.275, 0.004, 0.012, 0.062],
	]
	part.shell(rows, 38.0, 284.0, outside, inside, 26)
	# The rolled edge around the face, and the point behind.
	for side: float in [-1.0, 1.0]:
		var path: PackedVector3Array = []
		for row: Array in rows:
			var angle := deg_to_rad(37.0) * side
			path.append(Vector3(sin(angle) * row[1], row[0], row[3] - cos(angle) * row[2]))
		part.sweep(path, [0.010, 0.011, 0.011, 0.011, 0.011, 0.010, 0.008, 0.005], FigurePaint.tint(0.8), Vector3(side, 0, -0.6), 0.8, 6)
	part.strand(Vector3(0, 0.215, 0.10), Vector3(0, 0.21, 0.20), Vector3(0, 0.12, 0.225), 0.062, outside, Vector3(0, 1, 0.4), 0.8)
	part.loft([[-0.075, 0.125, 0.115, 0.020], [-0.045, 0.116, 0.104, 0.018], [-0.012, 0.092, 0.080, 0.014]], outside, 18)
	return part


static func _helm(look: FigureDefinition) -> PartMesh:
	var part := PartMesh.new()
	var steel := FigurePaint.metal(look.metal)
	var gold := FigurePaint.metal(look.trim)
	part.loft([[0.118, 0.112, 0.124, 0.006], [0.16, 0.110, 0.122, 0.006], [0.205, 0.090, 0.101, 0.006], [0.238, 0.054, 0.062, 0.006], [0.254, 0.002, 0.002, 0.006]], steel, 20)
	part.shell([[-0.02, 0.092, 0.090, 0.004], [0.03, 0.106, 0.112, 0.004], [0.12, 0.112, 0.124, 0.006]], 42.0, 276.0, steel, FigurePaint.cloth(look.under), 20)
	part.loft([[0.112, 0.116, 0.128, 0.006], [0.132, 0.116, 0.128, 0.006]], gold, 20)
	part.strand(Vector3(0, 0.255, -0.03), Vector3(0, 0.17, -0.15), Vector3(0, 0.052, -0.132), 0.014, gold, Vector3(0, 0, -1), 0.8, 0.4)
	for side: float in [-1.0, 1.0]:
		part.strand(Vector3(0.108 * side, 0.145, 0.0), Vector3(0.20 * side, 0.15, 0.01), Vector3(0.195 * side, 0.275, -0.02), 0.026, FigurePaint.cloth(look.metal.lightened(0.45)), Vector3(0, 0, -1), 0.9)
		part.ball(0.026, gold, Vector3(0.112 * side, 0.145, 0.0))
	return part


static func _plume() -> PartMesh:
	var part := PartMesh.new()
	for index in 6:
		var back := index * 0.022
		part.strand(Vector3(0, 0.245 - index * 0.006, -0.02 + back), Vector3(0, 0.33 - index * 0.02, 0.10 + back), Vector3(0, 0.16 - index * 0.075, 0.24 - index * 0.004), 0.026, FigurePaint.tint(0.95 - 0.10 * (index % 2)), Vector3(1, 0, 0), 0.6)
	return part
