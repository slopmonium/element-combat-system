class_name PoseLibrary
## The built-in figure's actions, by the names abilities use. How a figure carries its
## weapon shapes every action, so there is a set for each weapon, made when first needed.

const FALLBACK := &"cast"

static var _stances: Dictionary[FigureDefinition.Weapon, Stance] = {}
static var _clips: Dictionary[FigureDefinition.Weapon, Dictionary] = {}


static func names() -> Array:
	return _set_for(FigureDefinition.Weapon.CLUB).keys()


static func has(animation: StringName) -> bool:
	return _set_for(FigureDefinition.Weapon.CLUB).has(animation)


static func find(animation: StringName, weapon: FigureDefinition.Weapon) -> PoseClip:
	var clips := _set_for(weapon)
	return clips.get(animation, clips[FALLBACK])


static func stance_for(weapon: FigureDefinition.Weapon) -> Stance:
	if not _stances.has(weapon):
		_stances[weapon] = Stance.of(weapon)
	return _stances[weapon]


static func _set_for(weapon: FigureDefinition.Weapon) -> Dictionary:
	if not _clips.has(weapon):
		var stance := stance_for(weapon)
		var clips := {}
		clips.merge(BladeClips.all(stance))
		clips.merge(ClawClips.all(stance))
		clips.merge(GestureClips.all(stance))
		_clips[weapon] = clips
	return _clips[weapon]
