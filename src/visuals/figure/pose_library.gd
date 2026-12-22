class_name PoseLibrary
## The built-in figure's animations, by the names abilities use.
##
## Reading the numbers: arms and legs swing forward with +x; a raised arm sweeps to its
## left with +y; the torso leans forward with -x and turns left with +y; a weapon at
## x = -80 lines up with the arm.

static var _clips: Dictionary[StringName, PoseClip] = {}


static func has(animation: StringName) -> bool:
	if _clips.is_empty():
		_build()
	return _clips.has(animation)


static func find(animation: StringName) -> PoseClip:
	if _clips.is_empty():
		_build()
	return _clips.get(animation, _clips[&"cast"])


## How each weapon is carried when nothing is happening.
static func rest_for(weapon: FigureDefinition.Weapon) -> Dictionary:
	var rest := {
		&"arm_r": Vector3(12, 0, 14), &"fore_r": Vector3(38, 0, 0),
		&"arm_l": Vector3(8, 0, -14), &"fore_l": Vector3(30, 0, 0),
		&"weapon": Vector3(-10, 0, 0),
	}
	match weapon:
		FigureDefinition.Weapon.GREATSWORD:
			rest[&"arm_l"] = Vector3(24, -30, -4)
			rest[&"fore_l"] = Vector3(48, 0, 0)
			rest[&"weapon"] = Vector3(-4, 0, 0)
		FigureDefinition.Weapon.SHIELD:
			rest[&"arm_l"] = Vector3(35, -35, -10)
			rest[&"fore_l"] = Vector3(55, -20, 0)
		FigureDefinition.Weapon.CLAWS:
			rest[&"torso"] = Vector3(-14, 0, 0)
			rest[&"arm_r"] = Vector3(10, 0, 28)
			rest[&"arm_l"] = Vector3(10, 0, -28)
			rest[&"weapon"] = Vector3(-50, 0, 0)
			rest[&"offhand"] = Vector3(-50, 0, 0)
		FigureDefinition.Weapon.HAMMER, FigureDefinition.Weapon.MAUL:
			rest[&"weapon"] = Vector3(28, 0, 0)
		FigureDefinition.Weapon.SPEAR:
			rest[&"weapon"] = Vector3(22, 0, 0)
		FigureDefinition.Weapon.STAFF:
			rest[&"weapon"] = Vector3(40, 0, 0)
		FigureDefinition.Weapon.TOME:
			rest[&"arm_l"] = Vector3(35, -14, -8)
			rest[&"fore_l"] = Vector3(48, 0, 0)
	return rest


static func _build() -> void:
	var stance := { &"leg_l": Vector3(32, 0, 0), &"shin_l": Vector3(-26, 0, 0), &"leg_r": Vector3(-26, 0, 0), &"shin_r": Vector3(-14, 0, 0), &"lift": Vector3(0, -0.07, 0) }
	var brace := { &"leg_l": Vector3(-14, 0, 0), &"leg_r": Vector3(16, 0, 0), &"shin_r": Vector3(-22, 0, 0), &"lift": Vector3(0, -0.03, 0) }
	_clips[&"slash_right"] = PoseClip.new({
		0.0: {},
		0.32: _mix(brace, { &"torso": Vector3(0, -48, 0), &"arm_r": Vector3(80, -80, 0), &"fore_r": Vector3(25, 0, 0), &"weapon": Vector3(-65, 0, 0), &"arm_l": Vector3(40, -30, 0) }),
		0.5: _mix(stance, { &"torso": Vector3(-12, 8, 0), &"arm_r": Vector3(86, 5, 0), &"fore_r": Vector3(5, 0, 0), &"weapon": Vector3(-82, 0, 0), &"arm_l": Vector3(-20, 0, -30) }),
		0.62: _mix(stance, { &"torso": Vector3(-14, 48, 0), &"arm_r": Vector3(74, 70, 0), &"fore_r": Vector3(12, 0, 0), &"weapon": Vector3(-82, 0, 0), &"arm_l": Vector3(-35, 0, -35) }),
		1.0: {},
	})
	_clips[&"slash_left"] = PoseClip.new({
		0.0: {},
		0.32: _mix(brace, { &"torso": Vector3(0, 46, 0), &"arm_r": Vector3(84, 72, 0), &"fore_r": Vector3(35, 0, 0), &"weapon": Vector3(-65, 0, 0) }),
		0.5: _mix(stance, { &"torso": Vector3(-12, -5, 0), &"arm_r": Vector3(86, 0, 0), &"fore_r": Vector3(5, 0, 0), &"weapon": Vector3(-82, 0, 0), &"arm_l": Vector3(-20, 0, -30) }),
		0.62: _mix(stance, { &"torso": Vector3(-10, -48, 0), &"arm_r": Vector3(88, -65, 0), &"fore_r": Vector3(5, 0, 0), &"weapon": Vector3(-82, 0, 0), &"arm_l": Vector3(20, 0, -45) }),
		1.0: {},
	})
	_clips[&"overhead"] = PoseClip.new({
		0.0: {},
		0.3: _mix(brace, { &"torso": Vector3(16, -10, 0), &"arm_r": Vector3(168, 8, 0), &"arm_l": Vector3(160, -22, 0), &"fore_r": Vector3(38, 0, 0), &"fore_l": Vector3(38, 0, 0), &"weapon": Vector3(-20, 0, 0) }),
		0.42: _mix(brace, { &"torso": Vector3(20, -10, 0), &"arm_r": Vector3(176, 8, 0), &"arm_l": Vector3(168, -22, 0), &"fore_r": Vector3(42, 0, 0), &"fore_l": Vector3(42, 0, 0), &"weapon": Vector3(-10, 0, 0) }),
		0.5: _mix(stance, { &"torso": Vector3(-30, 0, 0), &"arm_r": Vector3(70, 10, 0), &"arm_l": Vector3(68, -28, 0), &"fore_r": Vector3(4, 0, 0), &"weapon": Vector3(-86, 0, 0) }),
		0.7: _mix(stance, { &"torso": Vector3(-36, 0, 0), &"arm_r": Vector3(52, 10, 0), &"arm_l": Vector3(50, -28, 0), &"fore_r": Vector3(4, 0, 0), &"weapon": Vector3(-80, 0, 0), &"lift": Vector3(0, -0.14, 0) }),
		1.0: {},
	})
	_clips[&"thrust"] = PoseClip.new({
		0.0: {},
		0.34: _mix(brace, { &"torso": Vector3(4, -44, 0), &"arm_r": Vector3(20, -10, 10), &"fore_r": Vector3(92, 0, 0), &"weapon": Vector3(-112, 38, 0), &"arm_l": Vector3(70, -20, 0) }),
		0.5: _mix(stance, { &"torso": Vector3(-18, 34, 0), &"arm_r": Vector3(92, -28, 0), &"fore_r": Vector3(2, 0, 0), &"weapon": Vector3(-88, 0, 0), &"arm_l": Vector3(-40, 0, -20) }),
		0.64: _mix(stance, { &"torso": Vector3(-20, 36, 0), &"arm_r": Vector3(92, -30, 0), &"fore_r": Vector3(2, 0, 0), &"weapon": Vector3(-88, 0, 0), &"arm_l": Vector3(-45, 0, -20) }),
		1.0: {},
	})
	_clips[&"spin"] = PoseClip.new({
		0.0: {},
		0.3: _mix(brace, { &"hips": Vector3(0, -50, 0), &"torso": Vector3(0, -20, 0), &"arm_r": Vector3(84, -60, 0), &"weapon": Vector3(-82, 0, 0) }),
		0.5: { &"hips": Vector3(0, 130, 0), &"torso": Vector3(-8, 10, 0), &"arm_r": Vector3(86, -40, 0), &"fore_r": Vector3(4, 0, 0), &"weapon": Vector3(-84, 0, 0), &"arm_l": Vector3(60, 60, -50), &"lift": Vector3(0, -0.05, 0) },
		0.74: { &"hips": Vector3(0, 340, 0), &"torso": Vector3(-8, 10, 0), &"arm_r": Vector3(84, -20, 0), &"fore_r": Vector3(4, 0, 0), &"weapon": Vector3(-84, 0, 0), &"arm_l": Vector3(60, 60, -50) },
		1.0: { &"hips": Vector3(0, 360, 0) },
	})
	_clips[&"claw_right"] = PoseClip.new({
		0.0: {},
		0.3: _mix(brace, { &"torso": Vector3(-4, -38, 0), &"arm_r": Vector3(125, -55, 0), &"fore_r": Vector3(40, 0, 0), &"weapon": Vector3(-75, 0, 0) }),
		0.5: _mix(stance, { &"torso": Vector3(-24, 18, 0), &"arm_r": Vector3(78, 18, 0), &"fore_r": Vector3(8, 0, 0), &"weapon": Vector3(-82, 0, 0), &"arm_l": Vector3(-30, 0, -35) }),
		0.64: _mix(stance, { &"torso": Vector3(-26, 42, 0), &"arm_r": Vector3(36, 58, 0), &"fore_r": Vector3(12, 0, 0), &"weapon": Vector3(-82, 0, 0), &"arm_l": Vector3(-40, 0, -40) }),
		1.0: {},
	})
	_clips[&"claw_left"] = PoseClip.new({
		0.0: {},
		0.3: _mix(brace, { &"torso": Vector3(-4, 38, 0), &"arm_l": Vector3(125, 55, 0), &"fore_l": Vector3(40, 0, 0), &"offhand": Vector3(-75, 0, 0) }),
		0.5: _mix(stance, { &"torso": Vector3(-24, -18, 0), &"arm_l": Vector3(78, -18, 0), &"fore_l": Vector3(8, 0, 0), &"offhand": Vector3(-82, 0, 0), &"arm_r": Vector3(-30, 0, 35) }),
		0.64: _mix(stance, { &"torso": Vector3(-26, -42, 0), &"arm_l": Vector3(36, -58, 0), &"fore_l": Vector3(12, 0, 0), &"offhand": Vector3(-82, 0, 0), &"arm_r": Vector3(-40, 0, 40) }),
		1.0: {},
	})
	_clips[&"claw_both"] = PoseClip.new({
		0.0: {},
		0.34: _mix(brace, { &"torso": Vector3(12, 0, 0), &"arm_r": Vector3(130, -60, 0), &"arm_l": Vector3(130, 60, 0), &"weapon": Vector3(-75, 0, 0), &"offhand": Vector3(-75, 0, 0) }),
		0.5: _mix(stance, { &"torso": Vector3(-30, 0, 0), &"arm_r": Vector3(80, 25, 0), &"arm_l": Vector3(80, -25, 0), &"weapon": Vector3(-82, 0, 0), &"offhand": Vector3(-82, 0, 0) }),
		0.66: _mix(stance, { &"torso": Vector3(-36, 0, 0), &"arm_r": Vector3(40, 60, 0), &"arm_l": Vector3(40, -60, 0), &"weapon": Vector3(-82, 0, 0), &"offhand": Vector3(-82, 0, 0) }),
		1.0: {},
	})
	_clips[&"pounce"] = PoseClip.new({
		0.0: {},
		0.2: { &"lift": Vector3(0, -0.28, 0), &"torso": Vector3(-30, 0, 0), &"leg_l": Vector3(60, 0, 0), &"shin_l": Vector3(-90, 0, 0), &"leg_r": Vector3(40, 0, 0), &"shin_r": Vector3(-90, 0, 0) },
		0.38: { &"lift": Vector3(0, 0.75, 0), &"hips": Vector3(-50, 0, 0), &"arm_r": Vector3(150, -20, 0), &"arm_l": Vector3(150, 20, 0), &"weapon": Vector3(-80, 0, 0), &"offhand": Vector3(-80, 0, 0), &"leg_l": Vector3(-20, 0, 0), &"leg_r": Vector3(-30, 0, 0) },
		0.5: _mix(stance, { &"lift": Vector3(0, -0.2, 0), &"torso": Vector3(-38, 0, 0), &"arm_r": Vector3(60, 20, 0), &"arm_l": Vector3(60, -20, 0), &"weapon": Vector3(-82, 0, 0), &"offhand": Vector3(-82, 0, 0) }),
		0.7: _mix(stance, { &"lift": Vector3(0, -0.2, 0), &"torso": Vector3(-34, 0, 0) }),
		1.0: {},
	})
	_clips[&"bash"] = PoseClip.new({
		0.0: {},
		0.32: _mix(brace, { &"torso": Vector3(4, 40, 0), &"arm_l": Vector3(40, 10, -20), &"fore_l": Vector3(80, 0, 0) }),
		0.5: _mix(stance, { &"torso": Vector3(-18, -34, 0), &"arm_l": Vector3(84, -30, 0), &"fore_l": Vector3(16, -30, 0), &"arm_r": Vector3(-30, 0, 24) }),
		0.66: _mix(stance, { &"torso": Vector3(-18, -38, 0), &"arm_l": Vector3(84, -34, 0), &"fore_l": Vector3(16, -30, 0), &"arm_r": Vector3(-34, 0, 24) }),
		1.0: {},
	})
	_clips[&"cast"] = PoseClip.new({
		0.0: {},
		0.32: _mix(brace, { &"torso": Vector3(4, -26, 0), &"arm_r": Vector3(62, -40, 0), &"fore_r": Vector3(88, 0, 0) }),
		0.5: { &"torso": Vector3(-10, 22, 0), &"arm_r": Vector3(94, -14, 0), &"fore_r": Vector3(4, 0, 0) },
		0.66: { &"torso": Vector3(-8, 20, 0), &"arm_r": Vector3(98, -14, 0), &"fore_r": Vector3(6, 0, 0) },
		1.0: {},
	})
	_clips[&"cast_big"] = PoseClip.new({
		0.0: {},
		0.36: { &"lift": Vector3(0, 0.22, 0), &"torso": Vector3(18, 0, 0), &"head": Vector3(16, 0, 0), &"arm_r": Vector3(165, -14, 0), &"arm_l": Vector3(165, 14, 0), &"fore_r": Vector3(8, 0, 0), &"fore_l": Vector3(8, 0, 0), &"leg_l": Vector3(-14, 0, 0), &"leg_r": Vector3(10, 0, 0), &"shin_r": Vector3(-40, 0, 0) },
		0.5: { &"torso": Vector3(-14, 0, 0), &"arm_r": Vector3(88, -58, 0), &"arm_l": Vector3(88, 58, 0), &"fore_r": Vector3(4, 0, 0), &"fore_l": Vector3(4, 0, 0) },
		0.74: { &"torso": Vector3(-10, 0, 0), &"arm_r": Vector3(80, -64, 0), &"arm_l": Vector3(80, 64, 0), &"fore_r": Vector3(8, 0, 0), &"fore_l": Vector3(8, 0, 0) },
		1.0: {},
	})
	_clips[&"plant"] = PoseClip.new({
		0.0: {},
		0.34: _mix(brace, { &"torso": Vector3(14, 0, 0), &"arm_r": Vector3(158, 12, 0), &"arm_l": Vector3(150, -24, 0), &"fore_r": Vector3(24, 0, 0), &"weapon": Vector3(80, 0, 0) }),
		0.5: { &"lift": Vector3(0, -0.3, 0), &"torso": Vector3(-24, 0, 0), &"arm_r": Vector3(64, 16, 0), &"arm_l": Vector3(60, -28, 0), &"fore_r": Vector3(16, 0, 0), &"weapon": Vector3(-140, 0, 0), &"leg_l": Vector3(74, 0, 0), &"shin_l": Vector3(-86, 0, 0), &"leg_r": Vector3(-10, 0, 0), &"shin_r": Vector3(-80, 0, 0) },
		0.76: { &"lift": Vector3(0, -0.3, 0), &"torso": Vector3(-20, 0, 0), &"arm_r": Vector3(64, 16, 0), &"arm_l": Vector3(60, -28, 0), &"fore_r": Vector3(16, 0, 0), &"weapon": Vector3(-140, 0, 0), &"leg_l": Vector3(74, 0, 0), &"shin_l": Vector3(-86, 0, 0), &"leg_r": Vector3(-10, 0, 0), &"shin_r": Vector3(-80, 0, 0) },
		1.0: {},
	})
	_clips[&"slam"] = PoseClip.new({
		0.0: { &"lift": Vector3(0, -0.2, 0) },
		0.34: { &"lift": Vector3(0, 1.2, 0), &"torso": Vector3(20, 0, 0), &"arm_r": Vector3(172, 8, 0), &"arm_l": Vector3(165, -22, 0), &"fore_r": Vector3(42, 0, 0), &"fore_l": Vector3(42, 0, 0), &"weapon": Vector3(-10, 0, 0), &"leg_l": Vector3(50, 0, 0), &"shin_l": Vector3(-90, 0, 0), &"leg_r": Vector3(10, 0, 0), &"shin_r": Vector3(-80, 0, 0) },
		0.43: { &"lift": Vector3(0, 1.25, 0), &"torso": Vector3(24, 0, 0), &"arm_r": Vector3(180, 8, 0), &"arm_l": Vector3(172, -22, 0), &"fore_r": Vector3(46, 0, 0), &"fore_l": Vector3(46, 0, 0), &"weapon": Vector3(0, 0, 0), &"leg_l": Vector3(50, 0, 0), &"shin_l": Vector3(-90, 0, 0), &"leg_r": Vector3(10, 0, 0), &"shin_r": Vector3(-80, 0, 0) },
		0.5: _mix(stance, { &"lift": Vector3(0, -0.24, 0), &"torso": Vector3(-38, 0, 0), &"arm_r": Vector3(62, 10, 0), &"arm_l": Vector3(60, -28, 0), &"fore_r": Vector3(4, 0, 0), &"weapon": Vector3(-86, 0, 0) }),
		0.72: _mix(stance, { &"lift": Vector3(0, -0.24, 0), &"torso": Vector3(-40, 0, 0), &"arm_r": Vector3(54, 10, 0), &"arm_l": Vector3(52, -28, 0), &"fore_r": Vector3(4, 0, 0), &"weapon": Vector3(-80, 0, 0) }),
		1.0: {},
	})
	_clips[&"dodge"] = PoseClip.new({
		0.0: { &"lift": Vector3(0, -0.2, 0) },
		0.2: _tucked(-90.0),
		0.5: _tucked(-200.0),
		0.78: _tucked(-330.0),
		1.0: { &"hips": Vector3(-360, 0, 0), &"lift": Vector3(0, -0.12, 0) },
	})
	_clips[&"rally"] = PoseClip.new({
		0.0: {},
		0.08: { &"torso": Vector3(14, 0, 0), &"head": Vector3(18, 0, 0), &"arm_r": Vector3(170, 0, 0), &"arm_l": Vector3(60, 60, -30), &"weapon": Vector3(-40, 0, 0) },
		0.2: { &"torso": Vector3(-6, 0, 0), &"arm_r": Vector3(130, 0, 0), &"arm_l": Vector3(70, 40, -30), &"weapon": Vector3(-40, 0, 0) },
		0.32: { &"torso": Vector3(14, 0, 0), &"head": Vector3(18, 0, 0), &"arm_r": Vector3(170, 0, 0), &"arm_l": Vector3(60, 60, -30), &"weapon": Vector3(-40, 0, 0) },
		0.42: { &"torso": Vector3(-6, 0, 0), &"arm_r": Vector3(130, 0, 0), &"arm_l": Vector3(70, 40, -30), &"weapon": Vector3(-40, 0, 0) },
		0.5: { &"torso": Vector3(20, 0, 0), &"head": Vector3(22, 0, 0), &"arm_r": Vector3(178, -20, 0), &"arm_l": Vector3(178, 20, 0), &"weapon": Vector3(-60, 0, 0) },
		1.0: {},
	})


static func _tucked(turn: float) -> Dictionary:
	return {
		&"hips": Vector3(turn, 0, 0), &"lift": Vector3(0, -0.42, 0),
		&"torso": Vector3(-40, 0, 0), &"head": Vector3(-30, 0, 0),
		&"leg_l": Vector3(110, 0, 0), &"shin_l": Vector3(-120, 0, 0),
		&"leg_r": Vector3(100, 0, 0), &"shin_r": Vector3(-120, 0, 0),
		&"arm_l": Vector3(60, 0, 0), &"fore_l": Vector3(70, 0, 0),
		&"arm_r": Vector3(60, 0, 0), &"fore_r": Vector3(70, 0, 0),
	}


static func _mix(legs: Dictionary, upper: Dictionary) -> Dictionary:
	return upper.merged(legs)
