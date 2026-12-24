class_name BeastBones
extends CommonsStonework
## The landmark of the Fang's land: the bones of a beast as long as a street. The road leads in
## through its jaws and out between its ribs.

const LAND := Emblem.Id.FANG
const BONE := Color("d8c7ae")
const OLD := Color("ab9688")
const HOLLOW := Color("4a3a48")
## How far out the snout is, and the first and the last of the ribs.
const SNOUT := 98.0
const RIBS := Vector2(114.0, 147.0)
const PAIRS := 9
const TALLEST := 15.0
## Pairs of which the left or the right one broke off.
const BROKEN: Dictionary[int, float] = {2: -1.0, 6: 1.0}


func _mossiness() -> float:
	return 0.28


func _raise(m: Masonry) -> void:
	for pair in PAIRS:
		var share := float(pair) / (PAIRS - 1)
		var tall := lerpf(8.0, TALLEST, sin(PI * pow(share, 0.75) * 0.86 + 0.25))
		_at(m, lerpf(RIBS.x, RIBS.y, share), func() -> void:
			for side: float in [-1.0, 1.0]:
				_rib(m, side, tall, 0.42 if BROKEN.get(pair, 0.0) == side else 1.0))
	for link in 17:
		_at(m, lerpf(RIBS.x - 5.0, RIBS.y + 9.0, link / 16.0), _link.bind(m, 1.0 - 0.45 * link / 16.0))
	_at(m, SNOUT, _skull.bind(m))


## Works at a point of the land's middle line, with -Z leading out and the ground at 0.
func _at(m: Masonry, out: float, work: Callable) -> void:
	var ahead := Emblem.direction(LAND)
	m.at(on_ground(CommonsPlan.spot(LAND, 0.0, out)), rad_to_deg(atan2(-ahead.x, -ahead.y)), work)


## [param kept] is how much of it still stands.
func _rib(m: Masonry, side: float, tall: float, kept: float) -> void:
	const STEPS := 8
	var foot := Vector3(side * tall * 0.30, -1.2, 0)
	var bow := Vector3(side * tall * 0.78, tall * 0.55, 0.6)
	var tip := Vector3(side * tall * 0.16, tall, 1.4)
	var path: PackedVector3Array = []
	var widths: PackedFloat32Array = []
	for step in STEPS + 1:
		var along := kept * step / STEPS
		path.append(foot.bezier_interpolate(foot.lerp(bow, 0.67), tip.lerp(bow, 0.67), tip, along))
		widths.append(tall * lerpf(0.062, 0.012, pow(along, 1.6)))
	_bone(m, PartMesh.new().sweep(path, widths, BONE, Vector3.BACK, 0.62, 7))


## A piece of the backbone, low enough to step over.
func _link(m: Masonry, size: float) -> void:
	var part := PartMesh.new()
	part.box(Vector3(1.5, 0.7, 1.35) * size, OLD, Vector3(0, -0.08, 0), Vector3(0, 0, 0))
	for side: float in [-1.0, 1.0]:
		part.box(Vector3(1.5, 0.34, 0.6) * size, OLD, Vector3(side * 1.35 * size, -0.02, 0.1), Vector3(0, side * 14.0, side * -7.0))
	_bone(m, part)


## A vault one walks through, with two fangs in front.
func _skull(m: Masonry) -> void:
	# Lofts stand upright. Laid down, their height leads out, and their back is above.
	var laid := Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3(0, 0.3, 0))
	var vault := PartMesh.new().shell([[0.0, 2.7, 3.7], [2.6, 3.1, 4.3], [5.2, 4.3, 6.0], [8.2, 4.7, 6.9], [11.0, 4.1, 6.2], [13.0, 3.2, 4.6]], 82.0, 196.0, BONE, OLD, 14)
	m.within(laid, _bone.bind(m, vault))
	for end: Array in [[0.0, 2.7, 3.7, 0.42], [13.0, 3.2, 4.6, 0.36]]:
		_bone(m, _rim(end[0], end[1], end[2], end[3]))
	for side: float in [-1.0, 1.0]:
		_bone(m, PartMesh.new().strand(Vector3(side * 1.75, 3.35, -0.1), Vector3(side * 2.1, 1.9, 0.9), Vector3(side * 1.7, 0.75, 0.2), 0.42, BONE, Vector3.BACK, 0.9))
		for tooth in 4:
			var back := -1.6 - tooth * 1.1
			m.shape(PartMesh.new().cone(0.0, 0.2, 0.9, BONE, Vector3(side * (2.75 + tooth * 0.12), 0.35, back), Vector3(0, 0, side * 8.0)))
		_bone(m, PartMesh.new().sweep([Vector3(side * 3.5, -0.5, 1.6), Vector3(side * 3.7, 0.25, -2.5), Vector3(side * 4.4, 0.1, -8.0)], [0.3, 0.5, 0.35], OLD, Vector3.UP, 1.0, 6))
		_bone(m, PartMesh.new().sweep([Vector3(side * 1.5, 6.1, -5.2), Vector3(side * 3.6, 6.3, -6.4), Vector3(side * 4.9, 4.4, -7.8)], [0.35, 0.62, 0.3], BONE, Vector3.BACK, 0.8, 7))
		m.shape(PartMesh.new().ball(1.0, HOLLOW, Vector3(side * 3.0, 4.2, -6.4), Vector3(0.75, 1.0, 1.35)))
	_bone(m, PartMesh.new().sweep([Vector3(0, 4.3, -0.6), Vector3(0, 6.6, -5.0), Vector3(0, 7.4, -9.0), Vector3(0, 5.8, -13.2)], [0.25, 0.42, 0.5, 0.2], BONE, Vector3.RIGHT, 1.2, 6))


## The thick edge of the vault, this far back.
func _rim(back: float, half: float, high: float, thick: float) -> PartMesh:
	const STEPS := 10
	var path: PackedVector3Array = []
	var widths: PackedFloat32Array = []
	for step in STEPS + 1:
		var angle := deg_to_rad(lerpf(-98.0, 98.0, float(step) / STEPS))
		path.append(Vector3(sin(angle) * half, 0.3 + cos(angle) * high, -back))
		widths.append(thick)
	return PartMesh.new().sweep(path, widths, BONE, Vector3.BACK, 0.8, 6)


## Seen and solid.
func _bone(m: Masonry, part: PartMesh) -> void:
	m.shape(part)
	m.solid(part)
