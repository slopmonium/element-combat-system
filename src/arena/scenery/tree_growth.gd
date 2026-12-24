class_name TreeGrowth
extends RefCounted
## How a windswept tree grows: its wood, and the masses its canopy hangs around.

const BARK := Color("7d6068")

## What the canopy hangs around, as centre and radius. Known once the wood has grown.
var masses: Array[Vector4] = []

var _chance := RandomNumberGenerator.new()


func _init(seed: int) -> void:
	_chance.seed = seed


## Trunk and branches. Leaves the masses behind.
func wood() -> PartMesh:
	var part := PartMesh.new()
	var lean := Vector3(_chance.randf_range(-0.9, 0.9), 0, _chance.randf_range(-0.9, 0.9))
	var crown := Vector3(0, _chance.randf_range(3.4, 4.2), 0) + lean
	var waist := crown * 0.5 + Vector3(-lean.z, 0, lean.x) * 0.35
	part.sweep([Vector3(0, -0.3, 0), waist * Vector3(0.5, 0.45, 0.5), waist, crown], [0.46, 0.27, 0.22, 0.13], BARK, Vector3.BACK, 1.0, 7)
	masses = [Vector4(crown.x, crown.y + 0.9, crown.z, 1.9)]
	for branch in 5:
		var angle := TAU * branch / 5.0 + _chance.randf_range(-0.4, 0.4)
		var tip := crown + Vector3(cos(angle) * _chance.randf_range(1.5, 2.4), _chance.randf_range(-0.3, 0.9), sin(angle) * _chance.randf_range(1.5, 2.4))
		part.sweep([waist.lerp(crown, 0.55), waist.lerp(tip, 0.6) + Vector3.UP * 0.3, tip], [0.15, 0.1, 0.04], BARK, Vector3.BACK, 1.0, 5)
		masses.append(Vector4(tip.x, tip.y + 0.35, tip.z, _chance.randf_range(1.0, 1.5)))
	return part



## Hangs clumps of leaves around the masses. Calls [param hang] for each, like [method Canopy.clothe].
func clothe(clumps: int, hang: Callable, size := 1.0) -> void:
	Canopy.clothe(masses, clumps, _chance, hang, size)
