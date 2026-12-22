class_name OutfitBuilder
## Clothes and armour over the body.


static func add(body: SkinnedBody, look: FigureDefinition) -> void:
	match look.outfit:
		FigureDefinition.Outfit.TUNIC:
			_tunic(body, look)
		FigureDefinition.Outfit.COAT:
			_coat(body, look)
		FigureDefinition.Outfit.ROBE:
			_robe(body, look)
		FigureDefinition.Outfit.PLATE:
			_plate(body, look)
	match look.collar:
		FigureDefinition.Collar.SCARF:
			_scarf(body, look)
		FigureDefinition.Collar.FUR:
			_fur(body, look)
	if look.cape:
		_cape(body, look)


## The trunk's outline, let out by [param ease], between two heights above the hips.
static func _bodice(look: FigureDefinition, ease: float, low: float, high: float) -> Array:
	var b := look.bulk
	var rows := [
		[-0.04, 0.124 * b, 0.1 * b, 0.0], [0.04, 0.115 * b, 0.092 * b, 0.0], [0.13, 0.095 * b, 0.08 * b, 0.0], [0.21, 0.101 * b, 0.084 * b, -0.004],
		[0.30, 0.119 * b, 0.1 * b, -0.01], [0.37, 0.13 * b, 0.1 * b, -0.008], [0.43, 0.13 * b, 0.084 * b, 0.0], [0.47, 0.095 * b, 0.066, 0.0], [0.495, 0.062, 0.056, 0.0],
	]
	return rows.filter(func(row: Array) -> bool: return row[0] >= low and row[0] <= high).map(
		func(row: Array) -> Array: return [row[0], row[1] + ease, row[2] + ease, row[3]])


static func _upper(body: SkinnedBody, part: PartMesh) -> void:
	body.bending(FigureRig.HIPS, FigureRig.TORSO, part, 0.09)


static func _skirted(body: SkinnedBody, look: FigureDefinition, part: PartMesh) -> void:
	body.swinging(SwayPlan.find(look, SwayPlan.SKIRT), part)


static func _belt(body: SkinnedBody, look: FigureDefinition, height: float, color: Color) -> void:
	var b := look.bulk
	var part := PartMesh.new()
	part.loft([[height - 0.024, 0.114 * b + 0.018, 0.092 * b + 0.018], [height + 0.024, 0.107 * b + 0.018, 0.087 * b + 0.018]], color, 20)
	part.box(Vector3(0.05, 0.056, 0.014), FigurePaint.metal(look.trim), Vector3(0, height, -0.09 * b - 0.022))
	part.box(Vector3(0.026, 0.030, 0.018), FigurePaint.glow(0.75), Vector3(0, height, -0.09 * b - 0.023))
	_upper(body, part)


## Calls [param dress] for each arm with the side, the upper joint and the lower one.
static func _each_arm(dress: Callable) -> void:
	dress.call(-1.0, FigureRig.ARM_L, FigureRig.FORE_L)
	dress.call(1.0, FigureRig.ARM_R, FigureRig.FORE_R)


static func _sleeves(body: SkinnedBody, look: FigureDefinition, color: Color, wrist: float) -> void:
	var b := look.bulk
	_each_arm(func(_side: float, arm: StringName, fore: StringName) -> void:
		body.bending(arm, fore, PartMesh.new().loft([
			[0.058, 0.02, 0.025], [0.045, 0.052 * b, 0.055 * b], [-0.01, 0.063 * b, 0.066 * b], [-0.10, 0.056 * b, 0.059 * b], [-0.20, 0.049 * b, 0.052 * b],
			[-0.28, 0.045 * b, 0.048 * b], [-0.36, lerpf(0.045 * b, wrist, 0.4), lerpf(0.047 * b, wrist, 0.4)], [-0.47, wrist, wrist * 1.08],
		], color, 14), 0.04))


static func _cuffs(body: SkinnedBody, look: FigureDefinition, width: float) -> void:
	_each_arm(func(_side: float, _arm: StringName, fore: StringName) -> void:
		var cuff := PartMesh.new()
		cuff.loft([[-0.205, width * 0.8, width * 0.86], [-0.205, width, width * 1.08], [-0.135, width * 1.10, width * 1.18], [-0.13, width * 0.8, width * 0.9]], FigurePaint.tint(0.8), 14)
		cuff.loft([[-0.199, width * 1.05, width * 1.13], [-0.212, width * 1.04, width * 1.12]], FigurePaint.metal(look.trim), 14)
		body.rigid(fore, cuff))


static func _tunic(body: SkinnedBody, look: FigureDefinition) -> void:
	var b := look.bulk
	var cloth := FigurePaint.cloth(look.cloth)
	var dark := FigurePaint.cloth(look.cloth.darkened(0.25))
	_upper(body, PartMesh.new().loft(_bodice(look, 0.012, -0.04, 0.48), cloth, 20))
	# A crossed front, edged in the emblem's colour.
	var front := PartMesh.new()
	front.sweep([Vector3(-0.055, 0.485, -0.052), Vector3(-0.02 * b, 0.37, -0.128 * b), Vector3(0.05 * b, 0.22, -0.094 * b - 0.008), Vector3(0.075 * b, 0.10, -0.075 * b - 0.012)], [0.014, 0.016, 0.015, 0.012], FigurePaint.tint(0.85), Vector3(0, 0, -1), 0.45, 6)
	front.loft([[0.465, 0.070, 0.066], [0.515, 0.060, 0.062, 0.002], [0.53, 0.063, 0.065, 0.004], [0.50, 0.055, 0.055, 0.002]], dark, 16)
	front.sweep([Vector3(0.12 * b, 0.45, -0.03), Vector3(0.0, 0.30, -0.115 * b - 0.012), Vector3(-0.112 * b - 0.012, 0.10, -0.02)], [0.014, 0.014, 0.014], FigurePaint.cloth(Color("4a3128")), Vector3(0, 0.2, -1), 0.4, 6)
	_upper(body, front)
	# Short cap sleeves over bare or wrapped arms.
	_each_arm(func(side: float, arm: StringName, fore: StringName) -> void:
		body.rigid(arm, PartMesh.new().loft([[0.062, 0.02, 0.03], [0.048, 0.055 * b, 0.058 * b], [0.0, 0.069 * b, 0.071 * b, 0.0, 0.006 * side], [-0.065, 0.074 * b, 0.074 * b, 0.0, 0.010 * side], [-0.066, 0.05 * b, 0.05 * b]], cloth, 14))
		body.rigid(arm, PartMesh.new().loft([[-0.055, 0.076 * b, 0.076 * b, 0.0, 0.010 * side], [-0.070, 0.077 * b, 0.077 * b, 0.0, 0.010 * side]], FigurePaint.metal(look.trim), 14))
		if not look.masked:
			body.rigid(arm, PartMesh.new().loft([[-0.05, 0.053 * b, 0.056 * b], [-0.15, 0.046 * b, 0.049 * b], [-0.215, 0.041 * b, 0.044 * b]], FigurePaint.skin(look.skin), 12))
		var bracer := PartMesh.new()
		bracer.loft([[-0.03, 0.044 * b, 0.047 * b], [-0.08, 0.047 * b, 0.050 * b], [-0.16, 0.038 * b, 0.041 * b], [-0.225, 0.033 * b, 0.036 * b]], FigurePaint.cloth(Color("4a3128")), 12)
		for at: float in [-0.055, -0.115, -0.175]:
			var wide := lerpf(0.052, 0.040, (-at - 0.055) / 0.12) * b
			bracer.loft([[at, wide, wide * 1.06], [at - 0.014, wide, wide * 1.06]], FigurePaint.tint(0.75), 12)
		body.rigid(fore, bracer))
	# A split skirt with a longer sash.
	var skirt := [[0.075, 0.107 * b + 0.012, 0.087 * b + 0.012], [0.0, 0.126 * b + 0.018, 0.104 * b + 0.018], [-0.09, 0.158 * b, 0.140 * b], [-0.19, 0.190 * b, 0.172 * b]]
	_skirted(body, look, PartMesh.new().shell(skirt, 16.0, 328.0, cloth, dark, 30, 9, 0.10, 0.028, FigurePaint.tint(0.8)))
	_skirted(body, look, PartMesh.new().shell([[0.06, 0.128 * b, 0.112 * b], [-0.10, 0.165 * b, 0.155 * b], [-0.26, 0.19 * b, 0.19 * b], [-0.42, 0.20 * b, 0.215 * b]], 150.0, 46.0, FigurePaint.tint(0.7), FigurePaint.tint(0.4), 8, 5, 0.08))
	_belt(body, look, 0.08, FigurePaint.cloth(Color("4a3128")))


static func _coat(body: SkinnedBody, look: FigureDefinition) -> void:
	var b := look.bulk
	var cloth := FigurePaint.cloth(look.cloth)
	var lining := FigurePaint.tint(0.55)
	_upper(body, PartMesh.new().loft(_bodice(look, 0.006, -0.04, 0.44), FigurePaint.cloth(look.under.lightened(0.55).lerp(look.trim, 0.12)), 18))
	_upper(body, PartMesh.new().shell(_bodice(look, 0.020, 0.0, 0.48), 24.0, 312.0, cloth, lining, 22))
	var front := PartMesh.new()
	for side: float in [-1.0, 1.0]:
		front.sweep([Vector3(0.058 * side, 0.50, -0.036), Vector3(0.068 * b * side, 0.40, -0.100 * b), Vector3(0.050 * b * side, 0.28, -0.122 * b), Vector3(0.040 * b * side, 0.12, -0.100 * b)], [0.022, 0.034, 0.026, 0.010], FigurePaint.tint(0.85), Vector3(0.35 * side, 0, -1), 0.28, 6)
		for button in 3:
			front.ball(0.0085, FigurePaint.metal(look.trim), Vector3(0.066 * b * side, 0.27 - button * 0.055, -0.108 * b - 0.010))
	front.shell([[0.455, 0.080, 0.072, 0.004], [0.50, 0.078, 0.076, 0.010], [0.545, 0.092, 0.092, 0.014]], 48.0, 264.0, cloth, lining, 16)
	_upper(body, front)
	_sleeves(body, look, cloth, 0.043 * b)
	_cuffs(body, look, 0.047 * b)
	var tails := [[0.09, 0.106 * b + 0.022, 0.086 * b + 0.022], [0.0, 0.128 * b + 0.024, 0.106 * b + 0.024], [-0.10, 0.168 * b, 0.150 * b], [-0.32, 0.212 * b, 0.202 * b, 0.01], [-0.52, 0.238 * b, 0.226 * b, 0.02]]
	_skirted(body, look, PartMesh.new().shell(tails, 26.0, 308.0, cloth, lining, 34, 8, 0.10, 0.028, FigurePaint.metal(look.trim)))
	_belt(body, look, 0.085, FigurePaint.cloth(look.under.darkened(0.2)))


static func _robe(body: SkinnedBody, look: FigureDefinition) -> void:
	var b := look.bulk
	var cloth := FigurePaint.cloth(look.cloth)
	var pale := FigurePaint.cloth(look.metal.lightened(0.35))
	_upper(body, PartMesh.new().loft(_bodice(look, 0.010, -0.04, 0.48), cloth, 20))
	var front := PartMesh.new()
	front.shell(_bodice(look, 0.017, 0.12, 0.44), -20.0, 40.0, pale, pale, 8)
	for lace in 4:
		var at := 0.15 + lace * 0.052
		front.box(Vector3(0.052, 0.006, 0.006), FigurePaint.metal(look.trim), Vector3(0, at, -0.084 * b - 0.022 - 0.006 * lace), Vector3(0, 0, 0))
	front.loft([[0.46, 0.066, 0.062], [0.515, 0.050, 0.054, -0.001], [0.545, 0.054, 0.058, 0.001], [0.51, 0.046, 0.048]], pale, 16)
	front.ball(0.017, FigurePaint.glow(0.9), Vector3(0, 0.485, -0.066))
	_upper(body, front)
	# A capelet over the shoulders.
	body.rigid(FigureRig.TORSO, PartMesh.new().shell([[0.445, 0.062, 0.060], [0.41, 0.135 * b, 0.092 * b], [0.34, 0.200 * b, 0.128 * b], [0.25, 0.222 * b, 0.148 * b]], 20.0, 320.0, FigurePaint.tint(0.8), FigurePaint.tint(0.5), 34, 12, 0.05, 0.020, FigurePaint.metal(look.trim)))
	# Bell sleeves, open at the wrist.
	_sleeves(body, look, cloth, 0.044 * b)
	_each_arm(func(_side: float, _arm: StringName, fore: StringName) -> void:
		var bell := [[-0.04, 0.045 * b, 0.050 * b], [-0.12, 0.060 * b, 0.075 * b, 0.010], [-0.21, 0.080 * b, 0.115 * b, 0.030], [-0.27, 0.090 * b, 0.140 * b, 0.050]]
		body.rigid(fore, PartMesh.new().shell(bell, 0.0, 359.0, cloth, FigurePaint.tint(0.6), 18, 0, 0.0, 0.018, FigurePaint.metal(look.trim))))
	# An open overskirt on a pleated one.
	var skirt := [[0.10, 0.100 * b, 0.084 * b], [0.02, 0.128 * b, 0.108 * b], [-0.16, 0.165 * b, 0.155 * b], [-0.42, 0.205 * b, 0.200 * b], [-0.74, 0.245 * b, 0.245 * b]]
	_skirted(body, look, PartMesh.new().pleated(skirt, pale, 14, 0.09, 42))
	var over := [[0.10, 0.100 * b + 0.012, 0.084 * b + 0.012], [0.02, 0.134 * b, 0.114 * b], [-0.16, 0.188 * b, 0.178 * b], [-0.40, 0.236 * b, 0.232 * b, 0.01], [-0.68, 0.275 * b, 0.28 * b, 0.02]]
	_skirted(body, look, PartMesh.new().shell(over, 30.0, 300.0, cloth, FigurePaint.tint(0.5), 36, 10, 0.08, 0.04, FigurePaint.tint(0.8)))
	_belt(body, look, 0.10, FigurePaint.tint(0.7))


static func _plate(body: SkinnedBody, look: FigureDefinition) -> void:
	var b := look.bulk
	var steel := FigurePaint.metal(look.metal)
	var gold := FigurePaint.metal(look.trim)
	var cloth := FigurePaint.cloth(look.cloth)
	_upper(body, PartMesh.new().loft(_bodice(look, 0.008, -0.04, 0.48), cloth, 20))
	var chest := PartMesh.new()
	chest.loft([[0.155, 0.098 * b + 0.012, 0.084 * b + 0.014, -0.004], [0.23, 0.110 * b + 0.012, 0.096 * b + 0.016, -0.010], [0.31, 0.126 * b + 0.012, 0.112 * b + 0.018, -0.014], [0.38, 0.132 * b + 0.010, 0.106 * b + 0.014, -0.010], [0.435, 0.118 * b + 0.008, 0.082 * b + 0.010, -0.002], [0.46, 0.085 * b, 0.066, 0.0]], steel, 22)
	chest.loft([[0.150, 0.098 * b + 0.018, 0.084 * b + 0.020, -0.004], [0.172, 0.100 * b + 0.018, 0.086 * b + 0.020, -0.005]], gold, 22)
	chest.loft([[0.455, 0.082, 0.072], [0.50, 0.060, 0.058], [0.52, 0.064, 0.062, 0.002]], steel, 16)
	chest.loft([[0.512, 0.066, 0.064, 0.001], [0.526, 0.067, 0.065, 0.002]], gold, 16)
	for side: float in [-1.0, 1.0]:
		chest.strand(Vector3(0, 0.215, -0.126 * b - 0.012), Vector3(0.052 * side, 0.255, -0.128 * b - 0.012), Vector3(0.092 * b * side, 0.375, -0.090 * b - 0.012), 0.010, gold, Vector3(0.4 * side, 0, -1), 0.5)
	chest.ball(0.021, FigurePaint.glow(0.9), Vector3(0, 0.285, -0.128 * b - 0.020), Vector3(0.8, 1.2, 0.6))
	_upper(body, chest)
	_sleeves(body, look, cloth, 0.036 * b)
	_each_arm(func(side: float, arm: StringName, fore: StringName) -> void:
		var shoulder := PartMesh.new()
		for layer in 3:
			var high := 0.088 - layer * 0.036
			var wide := (0.074 + layer * 0.007) * b
			var out := (0.008 + layer * 0.006) * side
			shoulder.loft([[high, 0.012, 0.012, 0.0, out], [high - 0.012, wide * 0.62, wide * 0.68, 0.0, out], [high - 0.040, wide * 0.95, wide, 0.0, out], [high - 0.068, wide, wide * 1.05, 0.0, out]], steel, 16)
			shoulder.loft([[high - 0.060, wide * 1.03, wide * 1.08, 0.0, out], [high - 0.074, wide * 1.04, wide * 1.09, 0.0, out]], gold if layer != 1 else FigurePaint.tint(0.85), 16)
		body.rigid(arm, shoulder)
		var gauntlet := PartMesh.new()
		gauntlet.loft([[0.010, 0.046 * b, 0.050 * b], [-0.05, 0.053 * b, 0.057 * b], [-0.14, 0.046 * b, 0.050 * b], [-0.225, 0.034 * b, 0.038 * b]], steel, 14)
		gauntlet.loft([[0.014, 0.049 * b, 0.053 * b], [-0.004, 0.051 * b, 0.055 * b]], gold, 14)
		gauntlet.loft([[-0.215, 0.037 * b, 0.041 * b], [-0.232, 0.037 * b, 0.041 * b]], gold, 14)
		body.rigid(fore, gauntlet))
	for shin: StringName in [FigureRig.SHIN_L, FigureRig.SHIN_R]:
		var greave := PartMesh.new()
		greave.shell([[0.055, 0.034 * b, 0.040 * b, -0.012], [0.02, 0.058 * b, 0.066 * b, -0.008], [-0.03, 0.060 * b, 0.072 * b, -0.004], [-0.16, 0.060 * b, 0.074 * b, 0.006], [-0.36, 0.043 * b, 0.054 * b, 0.0]], -100.0, 200.0, steel, cloth, 14)
		greave.strand(Vector3(0, 0.045, -0.052 * b), Vector3(0, -0.05, -0.092 * b), Vector3(0, -0.30, -0.054 * b), 0.010, gold, Vector3(0, 0, -1), 0.7)
		body.rigid(shin, greave)
	# Hip plates over a cloth skirt, open in front and long behind.
	var skirt := [[0.09, 0.106 * b + 0.012, 0.086 * b + 0.012], [0.0, 0.132 * b, 0.110 * b], [-0.14, 0.162 * b, 0.146 * b], [-0.34, 0.200 * b, 0.190 * b, 0.01], [-0.56, 0.225 * b, 0.225 * b, 0.02]]
	_skirted(body, look, PartMesh.new().shell(skirt, 58.0, 244.0, cloth, FigurePaint.tint(0.5), 30, 8, 0.09, 0.028, FigurePaint.metal(look.trim)))
	for side: float in [-1.0, 1.0]:
		var plate := [[0.055, 0.124 * b + 0.014, 0.100 * b + 0.018], [-0.02, 0.150 * b + 0.008, 0.128 * b + 0.008], [-0.14, 0.176 * b, 0.156 * b], [-0.19, 0.180 * b, 0.160 * b]]
		_skirted(body, look, PartMesh.new().shell(plate, 90.0 * side - 36.0, 72.0, steel, cloth, 8, 0, 0.0, 0.018, gold))
	var tabard := [[0.07, 0.12 * b, 0.092 * b + 0.022], [-0.06, 0.15 * b, 0.128 * b], [-0.24, 0.17 * b, 0.150 * b], [-0.44, 0.18 * b, 0.165 * b]]
	_skirted(body, look, PartMesh.new().shell(tabard, -24.0, 48.0, FigurePaint.tint(0.8), FigurePaint.tint(0.45), 8, 0, 0.0, 0.028, gold))
	_belt(body, look, 0.085, FigurePaint.cloth(look.under.darkened(0.2)))


static func _scarf(body: SkinnedBody, look: FigureDefinition) -> void:
	var part := PartMesh.new()
	part.loft([[0.425, 0.082, 0.076, 0.002], [0.445, 0.104, 0.098, 0.002], [0.480, 0.102, 0.096, 0.004], [0.500, 0.076, 0.070, 0.004]], FigurePaint.tint(0.85), 18)
	part.loft([[0.475, 0.072, 0.066, 0.002], [0.490, 0.092, 0.088, 0.0], [0.520, 0.088, 0.084, 0.002], [0.536, 0.060, 0.058, 0.004]], FigurePaint.tint(0.98), 18)
	body.rigid(FigureRig.TORSO, part)
	var ends := PartMesh.new()
	for side: float in [-1.0, 1.0]:
		ends.strand(Vector3(0.03 * side, 0.46, 0.085), Vector3(0.075 * side, 0.22, 0.165), Vector3(0.055 * side, -0.10 - 0.06 * side, 0.15), 0.034, FigurePaint.tint(0.9 if side > 0.0 else 0.78), Vector3(0, 0, 1), 0.16, 0.75)
	body.swinging(SwayPlan.find(look, SwayPlan.SCARF), ends)


## Tufts of fur around the shoulders.
static func _fur(body: SkinnedBody, look: FigureDefinition) -> void:
	var part := PartMesh.new()
	var pale := look.metal.lightened(0.45)
	for ring in 2:
		for index in 18:
			var angle := TAU * (index + 0.5 * ring) / 18.0
			var out := Vector3(sin(angle), 0, -cos(angle))
			var wide := Vector3(0.112 + ring * 0.026, 0, 0.082 + ring * 0.024) * Vector3(look.bulk, 0, look.bulk)
			var from := Vector3(out.x * wide.x * 0.7, 0.505 - ring * 0.030, out.z * wide.z * 0.7)
			var tip := Vector3(out.x * (wide.x + 0.052), 0.425 - ring * 0.036 - 0.012 * (index % 2), out.z * (wide.z + 0.052))
			part.strand(from, Vector3(tip.x * 1.02, from.y + 0.022, tip.z * 1.02), tip, 0.037, FigurePaint.cloth(pale.darkened(0.07 * ((index + ring) % 3))), out + Vector3(0, 1, 0), 0.62)
	body.rigid(FigureRig.TORSO, part)


static func _cape(body: SkinnedBody, look: FigureDefinition) -> void:
	var b := look.bulk
	var rows := [[0.455, 0.085 * b, 0.070 * b, 0.010], [0.42, 0.150 * b, 0.102 * b, 0.012], [0.32, 0.178 * b, 0.128 * b, 0.014], [0.12, 0.196 * b, 0.146 * b, 0.022], [-0.12, 0.222 * b, 0.190 * b, 0.034], [-0.36, 0.250 * b, 0.222 * b, 0.048], [-0.58, 0.268 * b, 0.238 * b, 0.060]]
	body.swinging(SwayPlan.find(look, SwayPlan.CAPE), PartMesh.new().shell(rows, 98.0, 164.0, FigurePaint.tint(0.84), FigurePaint.tint(0.5), 26, 7, 0.10, 0.045, FigurePaint.metal(look.trim)))
	var clasps := PartMesh.new()
	for side: float in [-1.0, 1.0]:
		clasps.ball(0.020, FigurePaint.metal(look.trim), Vector3(0.108 * b * side, 0.425, -0.045), Vector3(1, 1, 0.6))
	body.rigid(FigureRig.TORSO, clasps)
