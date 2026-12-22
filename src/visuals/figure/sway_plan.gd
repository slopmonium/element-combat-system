class_name SwayPlan
## Which parts of a figure's hair and clothes swing, by how it looks.

const CAPE := &"cape"
const SKIRT := &"skirt"
const HAIR := &"hair"
const SCARF := &"scarf"

const _LEGS: Array[StringName] = [FigureRig.LEG_L, FigureRig.LEG_R, FigureRig.SHIN_L, FigureRig.SHIN_R]


static func sheets(look: FigureDefinition) -> Array[SwaySheet]:
	var result: Array[SwaySheet] = [_skirt(look)]
	var hair := _hair(look)
	if hair:
		result.append(hair)
	if look.cape:
		result.append(_cape(look))
	if look.collar == FigureDefinition.Collar.SCARF:
		result.append(_scarf())
	return result


## The sheet of that name, or null if the figure has none.
static func find(look: FigureDefinition, title: StringName) -> SwaySheet:
	for sheet in sheets(look):
		if sheet.title == title:
			return sheet
	return null


static func _cape(look: FigureDefinition) -> SwaySheet:
	var b := look.bulk
	var sheet := SwaySheet.new(CAPE, FigureRig.TORSO, [112.0, 146.0, 180.0, 214.0, 248.0], [
		[0.36, 0.170 * b, 0.120 * b, 0.014], [0.12, 0.196 * b, 0.146 * b, 0.022], [-0.12, 0.222 * b, 0.190 * b, 0.034],
		[-0.36, 0.250 * b, 0.222 * b, 0.048], [-0.60, 0.270 * b, 0.240 * b, 0.060],
	])
	sheet.stiffness = 0.10
	sheet.drag = 0.16
	sheet.gravity = 0.85
	sheet.thickness = 0.07 # outside the skirt, which the legs push out too
	sheet.blocked_by = [FigureRig.TORSO, SKIRT]
	sheet.blocked_by.append_array(_LEGS)
	return sheet


## Coat tails, robes and tunics alike hang from the belt all the way around.
static func _skirt(look: FigureDefinition) -> SwaySheet:
	var b := look.bulk
	var outline: Array = []
	match look.outfit:
		FigureDefinition.Outfit.ROBE:
			outline = [[0.03, 0.130 * b, 0.108 * b, 0.0], [-0.24, 0.185 * b, 0.170 * b, 0.0], [-0.52, 0.225 * b, 0.215 * b, 0.0], [-0.80, 0.265 * b, 0.260 * b, 0.0]]
		FigureDefinition.Outfit.COAT, FigureDefinition.Outfit.PLATE:
			outline = [[0.03, 0.130 * b, 0.108 * b, 0.0], [-0.20, 0.180 * b, 0.160 * b, 0.0], [-0.44, 0.215 * b, 0.200 * b, 0.0], [-0.66, 0.240 * b, 0.230 * b, 0.0]]
		_:
			outline = [[0.02, 0.130 * b, 0.108 * b, 0.0], [-0.14, 0.175 * b, 0.158 * b, 0.0], [-0.40, 0.200 * b, 0.200 * b, 0.0]]
	var sheet := SwaySheet.new(SKIRT, FigureRig.HIPS, [0.0, 45.0, 90.0, 135.0, 180.0, 225.0, 270.0, 315.0], outline)
	sheet.closed = true
	sheet.stiffness = 0.75
	sheet.drag = 0.15
	sheet.gravity = 0.55
	# A robe has a second layer inside.
	sheet.thickness = 0.055 if look.outfit == FigureDefinition.Outfit.ROBE else 0.03
	sheet.blocked_by = _LEGS
	return sheet


static func _hair(look: FigureDefinition) -> SwaySheet:
	var sheet: SwaySheet = null
	match look.hair:
		FigureDefinition.Hair.LONG:
			sheet = SwaySheet.new(HAIR, FigureRig.HEAD, [100.0, 153.0, 207.0, 260.0], [[0.14, 0.105, 0.100, 0.03], [-0.02, 0.105, 0.085, 0.05], [-0.17, 0.095, 0.060, 0.07], [-0.34, 0.080, 0.035, 0.09]])
		FigureDefinition.Hair.BUN:
			sheet = SwaySheet.new(HAIR, FigureRig.HEAD, [160.0, 200.0], [[0.22, 0.05, 0.03, 0.12], [0.10, 0.08, 0.03, 0.15], [-0.02, 0.08, 0.03, 0.15], [-0.12, 0.08, 0.03, 0.14]])
		FigureDefinition.Hair.WILD:
			sheet = SwaySheet.new(HAIR, FigureRig.HEAD, [180.0], [[0.08, 0.0, 0.02, 0.12], [-0.06, 0.0, 0.03, 0.14], [-0.19, 0.0, 0.02, 0.14], [-0.32, 0.0, 0.01, 0.13]])
		FigureDefinition.Hair.HELM:
			sheet = SwaySheet.new(HAIR, FigureRig.HEAD, [180.0], [[0.30, 0.0, 0.08, 0.04], [0.16, 0.0, 0.10, 0.10], [0.00, 0.0, 0.08, 0.14], [-0.14, 0.0, 0.06, 0.16]])
		_:
			return null
	sheet.stiffness = 0.35
	sheet.drag = 0.22
	sheet.gravity = 0.45
	sheet.thickness = 0.025
	sheet.blocked_by = [FigureRig.TORSO]
	return sheet


static func _scarf() -> SwaySheet:
	var sheet := SwaySheet.new(SCARF, FigureRig.TORSO, [180.0], [[0.42, 0.0, 0.05, 0.07], [0.26, 0.0, 0.06, 0.08], [0.10, 0.0, 0.06, 0.08], [-0.06, 0.0, 0.06, 0.08]])
	sheet.stiffness = 0.08
	sheet.drag = 0.18
	sheet.gravity = 0.55
	sheet.thickness = 0.03
	sheet.blocked_by = [FigureRig.TORSO, FigureRig.HIPS]
	return sheet
