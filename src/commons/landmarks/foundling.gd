class_name Foundling
extends CommonsStonework
## A beast of stone that lies curled around a sleeping child, beside the way through a pass.
## Somebody brings it flowers.

const LAND := Emblem.Id.CRADLE
## Along the ridge from the middle of the pass, and to the clockwise side of it.
const AT := Vector2(6.0, -13.2)
const TONES: Array[Color] = [Color("b3a39c"), Color("d9c6b2"), Color("c4a79f"), Color("5d4a5c")]


## The bed of the beast is at 0, and one sees the child from +Z, from the way.
static func place() -> Transform3D:
	var way := Ridge.direction(LAND)
	var at := Ridge.spot(LAND, Ridge.PASS + AT.x, AT.y)
	return Transform3D(Basis(Vector3.UP, atan2(-way.x, -way.y)), on_ground(at, 0.22))


func _material() -> Material:
	return WorldMaterial.sculpted(0.3)


func _raise(m: Masonry) -> void:
	m.within(place(), func() -> void:
		m.body(Carving.part("foundling", TONES))
		m.up_close(func() -> void:
			m.within(Transform3D(Basis.from_scale(Vector3.ONE * 1.8), Vector3(0, 0.12, 3.0)), func() -> void:
				Posy.hold(m, Vector3(-0.3, 0, 0), 7, 1, Vector3(0.9, 0, -0.35).normalized())
				Posy.hold(m, Vector3(0.45, 0, 0.03), 5, 2, Vector3(-0.8, 0, -0.1).normalized())
				Posy.hold(m, Vector3(-0.85, 0, -0.12), 5, 3, Vector3(0.3, 0, -0.5).normalized()))))
