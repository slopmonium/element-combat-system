class_name VaultWork
## How the tall rooms of the Roots are closed above: walls lean in over a stretch, and beams cross the
## flat part in the middle.

const BEAMS_APART := 6.0


## From the top of a wall, at [param spring], up to a ceiling [param high] metres above the floor and
## [param lean] metres into the room, with a rib over each post.
static func lean_in(m: Masonry, stretch: RoomOutline.Stretch, spring: float, high: float, lean: float, tone: Color) -> void:
	var rise := high - spring
	var long := Vector2(lean, rise).length()
	var turned := Vector3(-rad_to_deg(atan2(rise, lean)), 0, 0)
	var middle := Vector3(0, spring + rise / 2.0, lean / 2.0)
	m.trim(Vector3(stretch.length, 0.3, long + 0.2), tone.darkened(0.2), middle + Vector3(0, 0.15, -0.15), turned)
	for along in stretch.posts():
		m.trim(Vector3(0.55, 0.4, long + 0.3), tone.lightened(0.12), middle + Vector3(along, -0.12, 0.12), turned)


## [param half] is that of the room.
static func close(m: Masonry, half: Vector2, high: float, lean: float, tone: Color) -> void:
	m.trim(Vector3(half.x * 2.0, 0.4, half.y * 2.0), tone.darkened(0.35), Vector3.UP * (high + 0.2))
	for axis: int in [0, 1]:
		var reach := half[axis]
		var count := floori((reach - lean) / BEAMS_APART)
		for index in range(-count, count + 1):
			var at := Vector3(index * BEAMS_APART, high - 0.2, 0) if axis == 0 else Vector3(0, high - 0.2, index * BEAMS_APART)
			var size := Vector3(0.6, 0.5, half.y * 2.0) if axis == 0 else Vector3(half.x * 2.0, 0.4, 0.6)
			m.trim(size, tone, at)
