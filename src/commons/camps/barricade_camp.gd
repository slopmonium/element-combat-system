class_name BarricadeCamp
extends CampSite
## Everything they could carry, piled up in a bow across the road. Heavy blows break it down
## piece by piece, and whoever is nimble climbs over.

## How far the bow is from the middle, how many pieces it has, and the angle between them.
const BOW := 9.4
const PIECES := 5
const APART := 25.0


func _ready() -> void:
	super()
	for index in PIECES:
		var angle := deg_to_rad((index - (PIECES - 1) / 2.0) * APART)
		var piece := BarricadePiece.new("%s_piece_%d" % [_title, index], index)
		piece.position = low(Vector2(sin(angle), cos(angle)) * BOW)
		piece.rotation.y = angle
		add_child(piece)


## What stays when all of it is broken: the ends, and what they live on behind it.
func _raise(m: Masonry) -> void:
	super(m)
	for side: float in [-1.0, 1.0]:
		var angle := deg_to_rad(side * APART * 2.72)
		m.at(low(Vector2(sin(angle), cos(angle)) * BOW), rad_to_deg(angle), func() -> void:
			for stake in 5:
				var foot := Vector3(-1.0 + stake * 0.5, -0.3, 0)
				Timber.pole(m, foot, foot + Vector3(side * 0.15, 2.3 + 0.3 * sin(stake * 2.4), 0.9), 0.1)
			m.bar(Vector3(2.4, 2.0, 0.5), Vector3(0, 1.0, 0.3)))
	m.at(low(Vector2(-5.6, -2.0)), 70.0, func() -> void:
		Timber.crate(m, Vector3(1.2, 0.9, 1.0), Vector3.ZERO)
		Timber.crate(m, Vector3(0.9, 0.7, 0.8), Vector3(0.1, 0.9, 0), 20.0))
	Timber.bench(m, Transform3D(Basis(Vector3.UP, -1.2), low(Vector2(2.8, -1.4))))
	Timber.chest(m, low(Vector2(4.6, -3.4)), -35.0, RoyalStone.GOLD)
	m.up_close(func() -> void: Coins.strew(m, low(Vector2(4.2, -2.5)), 9, 0.8, 5))


func _flag_place() -> Vector2:
	return Vector2(0, -5.4)
