class_name RibbonRun
extends CommonsStonework
## Pairs of poles with ribbons, leading over the downs to the rim. A gust comes after whoever
## runs through the first pair. The best time is painted on a board at the last one.

## Someone ran through a pair of poles.
signal passed(at: Vector3)
signal finished(at: Vector3)
## The gust begins to blow here, or has caught someone.
signal blew(at: Vector3)

const HIGH := 3.6
const RIBBON := 2.6
const RIBBON_WIDE := 0.32
const TONES: Array[Color] = [Color("e59a5c"), Color("f3e6c8"), Color("5fb7a8")]
const CAUGHT := Vector3(9.0, 7.5, 9.0)
## How fast ribbons rise and sink, a second.
const RISING := 5.0
const SINKING := 0.7
const LINES := 8
const GUST_LONG := 12.0
const GUST_STEPS := 9
const BOARD := Vector3(1.5, 0.75, 0.07)
const PAINT := Color("4a3a48")

var team: Team
var race := RibbonRace.new()

var _streamers: Array[Streamer] = []
var _strips: StripMesh
var _time := MeshInstance3D.new()
var _seconds := 0.0
## Where the gust is that blows out after a run. INF if there is none.
var _spent := INF


func _ready() -> void:
	super()
	var room := AABB(_at(RibbonCourse.gate(0)), Vector3.ZERO)
	for index in RibbonCourse.GATES.size():
		room = room.expand(_at(RibbonCourse.gate(index)))
		_tie(index)
	_strips = StripMesh.new(room.grow(8.0))
	add_child(_strips)
	_time.material_override = WorldMaterial.stone(0.0)
	_time.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_time.transform = _board() * Transform3D(Basis.IDENTITY, Vector3(0, 0, BOARD.z / 2.0 + 0.012))
	add_child(_time)
	race.begun.connect(func() -> void:
		_spent = INF
		_wave(0)
		blew.emit(_at(RibbonCourse.gate(0))))
	race.passed.connect(_wave)
	race.finished.connect(_on_finished)
	race.lost.connect(_on_lost)


func _physics_process(delta: float) -> void:
	if team and team.active:
		var at := team.active.global_position
		race.advance(Vector2(at.x, at.z), delta)
	if _spent < RibbonCourse.length() + GUST_LONG:
		_spent += RibbonCourse.SPEED * 1.6 * delta


func _process(delta: float) -> void:
	_seconds += delta
	for index in _streamers.size():
		var is_done := race.is_on() and index / 2 <= race.last
		var breeze := 0.10 + 0.14 * Wind.at(global_position).length()
		_streamers[index].raised = move_toward(_streamers[index].raised, 1.0 if is_done else breeze, (RISING if is_done else SINKING) * delta)
	if not _strips.is_due():
		return
	for streamer in _streamers:
		streamer.draw(_strips, _seconds)
	var gust := race.gust() if race.is_on() else _spent
	if gust < RibbonCourse.length() + GUST_LONG:
		_draw_gust(gust)
	_strips.show_bands()


## The time on the board, as people write it.
static func written(seconds: float) -> String:
	return "%.1f" % (floorf(seconds * 10.0) / 10.0)


func _on_finished(seconds: float) -> void:
	_spent = race.gust()
	for streamer in _streamers:
		streamer.raised = 1.0
	if is_equal_approx(seconds, race.best):
		_time.mesh = BrushWriting.paint(written(seconds), 0.42, PAINT).mesh()
	finished.emit(_at(RibbonCourse.gate(RibbonCourse.GATES.size() - 1)))


func _on_lost() -> void:
	var walker := team.active
	var at := Vector2(walker.global_position.x, walker.global_position.z)
	var ahead := RibbonCourse.place(race.gust() + 2.0) - RibbonCourse.place(race.gust())
	_spent = race.gust()
	if at.distance_to(RibbonCourse.place(race.gust())) < GUST_LONG:
		walker.motor.push(Vector3(ahead.x, 0, ahead.y).normalized() * CAUGHT + Vector3.UP * CAUGHT.y)
	blew.emit(walker.global_position)


func _wave(index: int) -> void:
	passed.emit(_at(RibbonCourse.gate(index)))


## Strokes that whirl around the course, up to where the gust is.
func _draw_gust(gust: float) -> void:
	var spine: PackedVector3Array = []
	var asides: PackedVector3Array = []
	for step in GUST_STEPS + 1:
		var at := RibbonCourse.place(gust - GUST_LONG * (1.0 - float(step) / GUST_STEPS))
		spine.append(Vector3(at.x, CommonsRelief.height(at) + 1.9, at.y))
	for step in GUST_STEPS + 1:
		var way := spine[mini(step + 1, GUST_STEPS)] - spine[maxi(step - 1, 0)]
		asides.append(way.cross(Vector3.UP).normalized())
	for line in LINES:
		# Each covers its own part of the gust.
		var first := line % 3
		var path: PackedVector3Array = []
		for step in range(first, first + GUST_STEPS - 1):
			var share := float(step) / GUST_STEPS
			var angle := line * TAU / LINES + share * 1.3 + _seconds * 2.6
			var reach := 1.5 + 0.7 * share + 0.3 * sin(line * 1.7)
			path.append(spine[step] + asides[step] * (cos(angle) * reach * 1.3) + Vector3.UP * (sin(angle) * reach * 0.75))
		WindLine.draw(_strips, path, 0.11)


func _tie(index: int) -> void:
	var ahead := RibbonCourse.ahead(index)
	for side in 2:
		var pole := RibbonCourse.poles(index)[side]
		_streamers.append(Streamer.new(_at(pole) + Vector3.UP * (HIGH - 0.15), Vector3(ahead.x, 0, ahead.y), RIBBON, RIBBON_WIDE, TONES[(index + side) % TONES.size()], index * 2.3 + side))


static func _at(at: Vector2) -> Vector3:
	return on_ground(at)


## Where the time is painted: on the right pole of the last pair, for whoever comes to it.
static func _board() -> Transform3D:
	var last := RibbonCourse.GATES.size() - 1
	var ahead := RibbonCourse.ahead(last)
	var pole := on_ground(RibbonCourse.poles(last)[1], 1.75)
	var back := Vector3(-ahead.x, 0, -ahead.y)
	return Transform3D(Basis.looking_at(-back), pole + back * 0.13)


func _mossiness() -> float:
	return 0.1


func _raise(m: Masonry) -> void:
	for index in RibbonCourse.GATES.size():
		for pole in RibbonCourse.poles(index):
			var foot := on_ground(pole)
			Timber.pole(m, foot + Vector3.DOWN * 0.6, foot + Vector3.UP * HIGH, 0.1)
			m.bar(Vector3(0.18, HIGH, 0.18), foot + Vector3.UP * HIGH / 2.0)
			m.shape(PartMesh.new().ball(0.13, RoyalStone.GOLD, foot + Vector3.UP * (HIGH + 0.05)))
			for stone in 4:
				var way := Vector3(sin(TAU * stone / 4 + index), 0, cos(TAU * stone / 4 + index))
				Boulder.raise(m, foot + way * 0.24 + Vector3.UP * 0.05, Vector3(0.36, 0.3, 0.32), index * 11 + stone, WorldMaterial.WORN)
	m.within(_board(), func() -> void:
		m.block(BOARD, Timber.PALE.lightened(0.12), Vector3.ZERO)
		for edge: float in [-1.0, 1.0]:
			m.trim(Vector3(0.07, BOARD.y + 0.1, BOARD.z + 0.04), Timber.WOOD, Vector3(edge * BOARD.x / 2.0, 0, 0)))
