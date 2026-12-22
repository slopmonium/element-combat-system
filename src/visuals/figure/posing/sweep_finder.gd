class_name SweepFinder
## Works out from a clip how the weapon travels when a blow lands.

const P := preload("res://src/visuals/figure/posing/figure_pose.gd")
const W := FigureDefinition.Weapon

## From the hand to the part that hits, in metres. Bare hands and claws are not listed.
const LENGTHS: Dictionary[int, float] = {
	W.GREATSWORD: 1.3, W.SHIELD: 0.4, W.HAMMER: 0.8, W.SPEAR: 1.4, W.CLUB: 0.6, W.STAFF: 0.9, W.MAUL: 0.95,
}
## The part of the path that counts, before and after the beat, as a share of the clip.
const AROUND := 0.05
const STEPS := 6
## A weapon is thrust and not swung if this share of its way leads away from the chest.
const PUSHED := 0.28
## Hands this close to the foremost one strike together with it. Metres.
const TOGETHER := 0.3


static func find(clip: PoseClip, beat: float, weapon: FigureDefinition.Weapon) -> Array[Sweep]:
	var landed := clip.sample(beat)
	var hands: Array[int] = [P.HAND_R]
	if weapon in [W.CLAWS, W.SHIELD]:
		hands.append(P.HAND_L)
	var foremost := INF
	for hand in hands:
		foremost = minf(foremost, _tip(landed, hand, weapon).z)
	var sweeps: Array[Sweep] = []
	for hand in hands:
		if _tip(landed, hand, weapon).z < foremost + TOGETHER:
			sweeps.append(_path_of(hand, clip, beat, weapon))
	return sweeps


static func _path_of(hand: int, clip: PoseClip, beat: float, weapon: FigureDefinition.Weapon) -> Sweep:
	var tips: PackedVector3Array = [] # seen from the chest
	for step in STEPS * 2 + 1:
		var pose := clip.sample(beat + AROUND * (float(step) / STEPS - 1.0))
		tips.append(_tip(pose, hand, weapon) - _placed(pose, P.HEART))
	if _outward(tips.slice(0, STEPS + 1)) > PUSHED:
		return Sweep.new(Vector3.ZERO, tips[STEPS].normalized())
	var axis := Vector3.ZERO
	var turn := 0.0
	for index in range(1, tips.size()):
		axis += tips[index - 1].normalized().cross(tips[index].normalized())
		turn += tips[index - 1].angle_to(tips[index])
	return Sweep.new(axis.normalized(), _halfway(tips, turn), rad_to_deg(turn))


## The share of a path that leads away from the chest.
static func _outward(path: PackedVector3Array) -> float:
	var length := 0.0
	for index in range(1, path.size()):
		length += path[index - 1].distance_to(path[index])
	return (path[-1].length() - path[0].length()) / maxf(length, 0.01)


## The direction that has as much of the turn before it as after it.
static func _halfway(path: PackedVector3Array, turn: float) -> Vector3:
	var passed := 0.0
	for index in range(1, path.size()):
		passed += path[index - 1].angle_to(path[index])
		if passed >= turn / 2.0:
			return path[index].normalized()
	return path[-1].normalized()


static func _tip(pose: FigurePose, hand: int, weapon: FigureDefinition.Weapon) -> Vector3:
	return _placed(pose, pose.parts[hand]) + _pointing(pose, hand, weapon) * _length(hand, weapon)


## The way an item points. An empty hand points away from the chest.
static func _pointing(pose: FigurePose, hand: int, weapon: FigureDefinition.Weapon) -> Vector3:
	if not LENGTHS.has(weapon):
		return (_placed(pose, pose.parts[hand]) - _placed(pose, P.HEART)).normalized()
	return _turned(pose) * pose.parts[P.AIM_L if hand == P.HAND_L else P.AIM_R].normalized()


static func _length(hand: int, weapon: FigureDefinition.Weapon) -> float:
	return LENGTHS.get(weapon, 0.0) if hand == P.HAND_R else 0.0


static func _placed(pose: FigurePose, at: Vector3) -> Vector3:
	return PoseSolver.MIDDLE + pose.parts[P.BODY_AT] + _turned(pose) * (at - PoseSolver.MIDDLE)


static func _turned(pose: FigurePose) -> Basis:
	return Basis.from_euler(pose.parts[P.BODY] * (PI / 180.0))
