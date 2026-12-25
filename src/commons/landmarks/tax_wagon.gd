class_name TaxWagon
extends CommonsStonework
## A wagon of the Crown that never arrived. Its chests are empty, and a trail of coins leads
## away from it, past the wall of demands to the barricade.

const LAND := Emblem.Id.TORCH
## On the Torch's side of its ridge toward the Swift's land, beside the way through the pass.
const ALONG := 123.0
const BESIDE := -13.5
const TO := Vector2(1.0, 107.0)
const BEND := Vector2(32.0, 122.0)


static func place() -> Vector2:
	return Ridge.spot(LAND, ALONG, BESIDE)


func _mossiness() -> float:
	return 0.15


func _raise(m: Masonry) -> void:
	m.at(on_ground(place()), -64.0, _wagon.bind(m))
	m.up_close(func() -> void:
		Coins.trail(m, place() + Vector2(2.5, 2.5), CommonsPlan.spot(LAND, BEND.x, BEND.y), CommonsPlan.spot(LAND, TO.x, TO.y), 300))


## On its side, wheels toward +Z.
func _wagon(m: Masonry) -> void:
	m.within(Transform3D(Basis.from_euler(Vector3(0.14, 0, 0.05)), Vector3(0, 0.1, 0)), func() -> void:
		m.block(Vector3(4.2, 2.1, 0.2), Timber.PALE, Vector3(0, 0.95, 0.4))
		m.block(Vector3(4.2, 0.16, 1.5), Timber.PALE.darkened(0.1), Vector3(0, 1.95, -0.4))
		m.block(Vector3(0.16, 2.0, 1.5), Timber.WOOD, Vector3(-2.05, 0.95, -0.4))
		RoyalStone.seal(m, 0.55, Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3(0.2, 2.06, -0.45)))
		RoyalStone.seal(m, 0.5, Transform3D(Basis.IDENTITY, Vector3(0, 0.95, 0.55)))
		for wheel: Vector2 in [Vector2(-1.45, 0.4), Vector2(1.45, 0.4), Vector2(-1.45, 1.75)]:
			Timber.wheel(m, 0.66, Transform3D(Basis(Vector3.RIGHT, 0.05), Vector3(wheel.x, wheel.y, 0.85))))
	Timber.wheel(m, 0.66, Transform3D(Basis.from_euler(Vector3(PI / 2.0 - 0.12, 0, 0)), Vector3(3.6, 0.12, 1.4)))
	Timber.pole(m, Vector3(-2.1, 0.5, 0.3), Vector3(-4.6, 0.1, 0.9), 0.09)
	Timber.chest(m, Vector3(1.9, 0, -1.9), 28.0)
	Timber.chest(m, Vector3(-0.3, 0, -2.6), -12.0)
	m.up_close(func() -> void: Coins.strew(m, Vector3(1.2, 0, -2.6), 14, 1.2, 77))
