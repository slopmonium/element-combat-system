class_name Stairwell
extends StaticBody3D
## The walls beside the sunken steps, and the passage that leads on from their foot.

const DARK := Color("4a4052")
const FAINT := Color("ffe2a0")


func _ready() -> void:
	Stonework.fill(self, "commons_stairwell", Stonework.once(_raise), WorldMaterial.stone(0.15))


func _raise(m: Masonry) -> void:
	const HALF := CourtOpening.WIDE / 2.0
	const FOOT := -CourtOpening.LONG / 2.0
	const DEEP := CourtOpening.DEPTH + 1.2
	const TOP := -0.02 # just under the floor
	var end := FOOT - CourtOpening.PASSAGE
	for side: float in [-1.0, 1.0]:
		var x := side * (HALF + 0.35)
		m.block(Vector3(0.7, DEEP + TOP, CourtOpening.LONG), WorldMaterial.WORN, Vector3(x, TOP - (DEEP + TOP) / 2.0, 0))
		m.block(Vector3(0.7, CourtOpening.HIGH + 1.2, CourtOpening.PASSAGE), WorldMaterial.DEEP, Vector3(x, -CourtOpening.DEPTH + CourtOpening.HIGH / 2.0 - 0.3, FOOT - CourtOpening.PASSAGE / 2.0))
		m.light(Vector3(0.06, 0.06, CourtOpening.LONG), FAINT, Vector3(side * (HALF - 0.02), -0.5, 0))
	m.block(Vector3(CourtOpening.WIDE + 1.4, 0.8, CourtOpening.PASSAGE + 0.6), WorldMaterial.DEEP, Vector3(0, -CourtOpening.DEPTH - 0.4, FOOT - CourtOpening.PASSAGE / 2.0))
	m.block(Vector3(CourtOpening.WIDE + 1.4, CourtOpening.DEPTH - CourtOpening.HIGH - 0.9, CourtOpening.PASSAGE), WorldMaterial.WORN, Vector3(0, (-0.9 - CourtOpening.DEPTH + CourtOpening.HIGH) / 2.0, FOOT - CourtOpening.PASSAGE / 2.0))
	m.block(Vector3(CourtOpening.WIDE + 1.4, CourtOpening.HIGH + 1.0, 0.5), DARK.darkened(0.6), Vector3(0, -CourtOpening.DEPTH + CourtOpening.HIGH / 2.0, end))
