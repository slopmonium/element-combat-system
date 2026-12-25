class_name OathArch
extends CommonsStonework
## Two hands of stone that reach out of the rock on either side of a pass, and hold each other
## over it. One wears a ring, the other a bracelet of string.

const LAND := Emblem.Id.CROWN
## How high over the pass they meet.
const HIGH := 8.2
const SKIN := Color("cbb8aa")
const OTHER_SKIN := Color("b99a92")
const STRINGS: Array[Color] = [Color("d9728f"), Color("e8d9b8"), Color("7fae8c")]


## Where they meet, with +X along the ridge and +Z through the pass.
static func place() -> Transform3D:
	var ahead := Ridge.direction(LAND)
	return Transform3D(Basis(Vector3.UP, atan2(-ahead.y, ahead.x)), on_ground(Ridge.spot(LAND, Ridge.PASS, 0.0), HIGH))


func _mossiness() -> float:
	return 0.45


func _raise(m: Masonry) -> void:
	m.within(place(), func() -> void:
		m.body(Carving.part("clasped_hands", [SKIN, RoyalStone.ROBE, RoyalStone.GOLD, OTHER_SKIN]))
		_ring(m)
		m.at(Vector3.ZERO, 180.0, _bracelet.bind(m)))


func _ring(m: Masonry) -> void:
	m.within(Transform3D(Basis(Quaternion(Vector3.UP, Vector3(0.55, -0.80, -0.05).normalized())), Vector3(1.20, -0.62, 0.68)), func() -> void:
		m.shape(PartMesh.new().sweep([Vector3(0, -0.13, 0), Vector3(0, 0.13, 0)], [0.55, 0.55], RoyalStone.GOLD, Vector3.BACK, 1.0, 12))
		m.shape(PartMesh.new().ball(0.20, Color("8c3f46"), Vector3(0, 0, 0.55))))


func _bracelet(m: Masonry) -> void:
	for strand in STRINGS.size():
		var path: PackedVector3Array = []
		var widths: PackedFloat32Array = []
		for step in 25:
			var angle := TAU * step / 24.0
			path.append(Vector3(-3.5 + 0.22 * sin(angle * 3.0 + strand * TAU / 3.0), cos(angle) * 1.16, 0.46 + sin(angle) * 1.0))
			widths.append(0.09)
		m.shape(PartMesh.new().sweep(path, widths, STRINGS[strand], Vector3.RIGHT, 1.0, 5))
		m.shape(PartMesh.new().sweep([Vector3(-3.5, -1.1, 0.5), Vector3(-3.6 + strand * 0.18, -1.9, 0.6), Vector3(-3.75 + strand * 0.3, -2.5 - strand * 0.2, 0.55)], [0.09, 0.08, 0.05], STRINGS[strand], Vector3.RIGHT, 1.0, 5))
