class_name TentCamp
extends CampSite
## Tents of hide within a ring of stakes.

const HIDE := Color("8d6a55")


func _raise(m: Masonry) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = _title.hash()
	_stakes(m, chance)
	var side := _definition.wide * 0.6
	for tent: Vector3 in [Vector3(-side, -0.6, 62.0), Vector3(side, 0.8, -70.0)]:
		m.at(low(Vector2(tent.x, tent.y)), tent.z, _tent.bind(m))
	super(m)


## Around the camp but for the way in, leaning outward.
func _stakes(m: Masonry, chance: RandomNumberGenerator) -> void:
	const COUNT := 26
	for index in COUNT:
		var angle := lerpf(PI * 0.68, PI * 2.32, float(index) / (COUNT - 1)) # +Z is a quarter turn
		if chance.randf() < 0.14:
			continue
		var out := Vector2.from_angle(angle + chance.randf_range(-0.04, 0.04))
		var foot := low(out * _definition.wide)
		var tip := foot + Vector3(out.x, 0, out.y) * chance.randf_range(0.5, 0.95) + Vector3.UP * chance.randf_range(1.6, 2.4)
		var stake := PartMesh.new().sweep([foot + Vector3.DOWN * 0.3, foot.lerp(tip, 0.8), tip], [0.13, 0.11, 0.015], Timber.WOOD, Vector3(-out.y, 0, out.x), 1.0, 5)
		m.shape(stake)
		m.solid(stake)


## Hides over a ridge pole, open in front.
func _tent(m: Masonry) -> void:
	const HALF := 1.5
	const TALL := 2.3
	const LONG := 3.4
	var lean := rad_to_deg(atan2(HALF, TALL))
	for side: float in [-1.0, 1.0]:
		m.block(Vector3(0.07, Vector2(HALF, TALL).length() + 0.25, LONG), HIDE.darkened(0.08 if side > 0.0 else 0.0), Vector3(side * HALF * 0.5, TALL * 0.5, 0), Vector3(0, 0, side * lean))
	Timber.pole(m, Vector3(0, TALL, LONG * 0.62), Vector3(0, TALL, -LONG * 0.62), 0.06)
	m.trim(Vector3(1.7, 1.5, 0.05), HIDE.darkened(0.3), Vector3(0, 0.75, -LONG * 0.44))
