class_name OpenBook
extends CommonsStonework
## A book of stone that lies open in a pass, as wide as the pass is. One walks through it
## along its fold.

const LAND := Emblem.Id.VEIL
## How far each page leans against the rock, and its size.
const LEAN := 31.0
const PAGE := Vector3(5.4, 1.3, 6.6)
const PAPER := Color("d6c6b0")
const EDGE := Color("b39c8e")
const COVER := Color("6a5480")
const INK := Color("3f3247")
const LAW := "WHAT IS NOT\nWRITTEN HERE\nIS NOT SO"
const STRUCK := "SOMEBODY SAW IT\nSOMEBODY WROTE\nIT DOWN AND\nSOMEBODY ELSE\nREAD IT"
const WORDS := """What is not written here is not so.
On the other page every line is struck out, neatly, with a ruler."""


## The middle of its fold, with +X along the ridge and +Z toward the Crown's land.
static func place() -> Transform3D:
	var ahead := Ridge.direction(LAND)
	return Transform3D(Basis(Vector3.UP, atan2(-ahead.y, ahead.x)), on_ground(Ridge.spot(LAND, Ridge.PASS, 0.0), 0.18))


func _ready() -> void:
	super()
	var inscription := Inscription.new(WORDS, 4.2)
	inscription.position = place() * Vector3(0, 1.0, 0)
	add_child(inscription)


func _mossiness() -> float:
	return 0.3


func _raise(m: Masonry) -> void:
	m.within(place(), func() -> void:
		m.block(Vector3(1.0, 1.4, PAGE.z), PAPER, Vector3(0, -0.62, 0))
		m.trim(Vector3(0.08, 0.03, PAGE.z), EDGE.darkened(0.3), Vector3(0, 0.09, 0))
		for side: float in [-1.0, 1.0]:
			m.within(Transform3D(Basis(Vector3.BACK, deg_to_rad(side * LEAN)), Vector3(side * 0.3, 0.08, 0)), _page.bind(m, side))
		# Its ribbon hangs out at the end.
		m.shape(PartMesh.new().sweep([Vector3(0, 0.12, -1.0), Vector3(0.05, 0.12, 3.3), Vector3(0.1, -0.35, 3.75), Vector3(0.5, -0.8, 5.0)], [0.2, 0.2, 0.2, 0.2], Color("a8465a"), Vector3.UP, 0.12, 5)))


func _page(m: Masonry, side: float) -> void:
	var middle := side * PAGE.x / 2.0
	m.block(PAGE, PAPER, Vector3(middle, -PAGE.y / 2.0, 0))
	for sheet in 3:
		m.trim(Vector3(PAGE.x + 0.04, 0.06, PAGE.z + 0.06), EDGE, Vector3(middle, -0.28 - sheet * 0.3, 0))
	m.trim(Vector3(PAGE.x + 0.4, 0.3, PAGE.z + 0.6), COVER, Vector3(middle + side * 0.2, -PAGE.y - 0.1, 0))
	# Written so that whoever comes from the Crown's land can read it.
	m.within(Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3(middle + side * 0.1, 0.012, 0)), func() -> void:
		if side < 0.0:
			m.shape(BrushWriting.paint(LAW, 0.46, INK, 4))
			m.shape(RoyalStone.emblem(Emblem.Id.CROWN, RoyalStone.GOLD), Transform3D(Basis.from_scale(Vector3.ONE * 0.5), Vector3(0, 2.4, 0)))
		else:
			_struck_out(m))


func _struck_out(m: Masonry) -> void:
	const LETTER := 0.36
	var lines := STRUCK.split("\n")
	m.shape(BrushWriting.paint(STRUCK, LETTER, INK.lerp(PAPER, 0.35), 9))
	for line in lines.size():
		var high := ((lines.size() - 1) / 2.0 - line) * BrushWriting.LINE * LETTER / 4.0
		m.trim(Vector3(4.6, LETTER * 0.62, 0.02), INK, Vector3(0, high, 0.008))
