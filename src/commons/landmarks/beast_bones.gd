class_name BeastBones
extends CommonsStonework
## The landmark of the Fang's land: the bones of a beast as long as a street. The road leads in
## through its jaws and out between its ribs.

const LAND := Emblem.Id.FANG
const BONE := Color("d8c7ae")
const OLD := Color("ab9688")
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
				_rib(m, side, tall, BROKEN.get(pair, 0.0) == side))
	for link in 17:
		_at(m, lerpf(RIBS.x - 5.0, RIBS.y + 9.0, link / 16.0), _link.bind(m, 1.0 - 0.45 * link / 16.0))
	_at(m, SNOUT, _skull.bind(m))


func _at(m: Masonry, out: float, work: Callable) -> void:
	at_spot(m, LAND, 0.0, out, work)


## They were carved ten metres tall.
func _rib(m: Masonry, side: float, tall: float, broken: bool) -> void:
	m.body(Carving.part("beast_rib_stump" if broken else "beast_rib", [BONE], side < 0.0), Transform3D(Basis.from_scale(Vector3.ONE * tall / 10.0), Vector3.ZERO))


## A piece of the backbone, low enough to step over.
func _link(m: Masonry, size: float) -> void:
	m.shape(Carving.part("beast_link", [OLD]), Transform3D(Basis.from_scale(Vector3.ONE * size), Vector3.ZERO))
	m.bar(Vector3(1.5, 0.7, 1.35) * size, Vector3(0, -0.08, 0)) # one gets stuck on round flanks


## A vault one walks through, with two fangs in front.
func _skull(m: Masonry) -> void:
	m.body(Carving.part("beast_skull", [BONE, OLD]))
