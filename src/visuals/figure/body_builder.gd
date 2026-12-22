class_name BodyBuilder
## The body under the outfit: trunk, limbs, hands and boots.


static func add(body: SkinnedBody, look: FigureDefinition) -> void:
	_add_trunk(body, look)
	for side: float in [-1.0, 1.0]:
		var left := side < 0.0
		_add_leg(body, look, FigureRig.LEG_L if left else FigureRig.LEG_R, FigureRig.SHIN_L if left else FigureRig.SHIN_R, FigureRig.FOOT_L if left else FigureRig.FOOT_R)
		_add_arm(body, look, side, FigureRig.ARM_L if left else FigureRig.ARM_R, FigureRig.FORE_L if left else FigureRig.FORE_R)


static func _add_trunk(body: SkinnedBody, look: FigureDefinition) -> void:
	var b := look.bulk
	body.bending(FigureRig.HIPS, FigureRig.TORSO, PartMesh.new().loft([
		[-0.09, 0.03 * b, 0.03], [-0.07, 0.112 * b, 0.09], [-0.02, 0.124 * b, 0.1 * b], [0.05, 0.114 * b, 0.092 * b],
		[0.13, 0.095 * b, 0.08 * b], [0.21, 0.101 * b, 0.084 * b, -0.004], [0.30, 0.119 * b, 0.1 * b, -0.01],
		[0.37, 0.13 * b, 0.1 * b, -0.008], [0.43, 0.128 * b, 0.082 * b], [0.475, 0.092 * b, 0.062], [0.50, 0.05, 0.048],
	], FigurePaint.cloth(look.under), 18), 0.09)
	body.rigid(FigureRig.TORSO, PartMesh.new().loft([[0.42, 0.045, 0.046], [0.46, 0.037, 0.04], [0.55, 0.036, 0.042, -0.006]], FigurePaint.skin(look.skin), 12))


static func _add_leg(body: SkinnedBody, look: FigureDefinition, leg: StringName, shin: StringName, foot: StringName) -> void:
	var b := look.bulk
	var leather := FigurePaint.cloth(look.under.lerp(Color("7a5240"), 0.45))
	# Slim at the top, where it is under the outfit and would poke through.
	body.bending(leg, shin, PartMesh.new().loft([
		[0.04, 0.052 * b, 0.056 * b], [-0.06, 0.066 * b, 0.070 * b], [-0.20, 0.067 * b, 0.072 * b], [-0.34, 0.056 * b, 0.061 * b],
		[-0.45, 0.047 * b, 0.053 * b, -0.004], [-0.53, 0.047 * b, 0.056 * b, 0.008], [-0.61, 0.05 * b, 0.06 * b, 0.012],
		[-0.74, 0.038 * b, 0.044 * b, 0.008], [-0.84, 0.031 * b, 0.036 * b],
	], FigurePaint.cloth(look.under.lightened(0.06)), 14))
	var boot := PartMesh.new()
	boot.loft([[-0.085, 0.058 * b, 0.068 * b, 0.008], [-0.18, 0.055 * b, 0.065 * b, 0.012], [-0.30, 0.042 * b, 0.049 * b, 0.007], [-0.385, 0.038 * b, 0.046 * b, -0.002], [-0.42, 0.04 * b, 0.05 * b, -0.006]], leather, 14)
	boot.loft([[-0.375, 0.030 * b, 0.04, -0.012], [-0.405, 0.038 * b, 0.070, -0.026], [-0.435, 0.042 * b, 0.092, -0.040], [-0.452, 0.043 * b, 0.098, -0.042], [-0.453, 0.002, 0.002, -0.05]], leather, 14)
	boot.loft([[-0.452, 0.045 * b, 0.101, -0.042], [-0.47, 0.045 * b, 0.101, -0.042], [-0.47, 0.002, 0.002, -0.05]], FigurePaint.cloth(look.under.darkened(0.55)), 14)
	boot.loft([[-0.055, 0.060 * b, 0.069 * b, 0.007], [-0.07, 0.068 * b, 0.078 * b, 0.008], [-0.11, 0.065 * b, 0.075 * b, 0.009], [-0.115, 0.055 * b, 0.065 * b, 0.009]], FigurePaint.cloth(look.cloth.darkened(0.15)), 14)
	boot.loft([[-0.10, 0.067 * b, 0.077 * b, 0.009], [-0.118, 0.067 * b, 0.077 * b, 0.009]], FigurePaint.metal(look.trim), 14)
	body.bending(shin, foot, boot, 0.03)


static func _add_arm(body: SkinnedBody, look: FigureDefinition, side: float, arm: StringName, fore: StringName) -> void:
	var b := look.bulk
	body.bending(arm, fore, PartMesh.new().loft([
		[0.05, 0.02, 0.025], [0.035, 0.045 * b, 0.048 * b], [-0.01, 0.054 * b, 0.057 * b], [-0.09, 0.048 * b, 0.051 * b], [-0.19, 0.040 * b, 0.043 * b],
		[-0.28, 0.034 * b, 0.037 * b], [-0.35, 0.036 * b, 0.038 * b], [-0.44, 0.030 * b, 0.032 * b], [-0.53, 0.024 * b, 0.026 * b],
	], FigurePaint.cloth(look.under.lightened(0.04)), 12), 0.04)
	var hand := PartMesh.new()
	var glove := FigurePaint.cloth(look.under.darkened(0.2)) if look.masked else FigurePaint.skin(look.skin)
	hand.loft([[-0.225, 0.021, 0.024], [-0.255, 0.026, 0.036], [-0.285, 0.031, 0.042, -0.003], [-0.315, 0.028, 0.040, -0.004], [-0.332, 0.016, 0.026, -0.004], [-0.334, 0.002, 0.002, -0.004]], glove, 10)
	hand.strand(Vector3(-0.010 * side, -0.25, -0.03), Vector3(-0.02 * side, -0.27, -0.055), Vector3(-0.03 * side, -0.305, -0.04), 0.013, glove, Vector3(-side, 0, 0), 0.9, 0.7)
	body.rigid(fore, hand)
