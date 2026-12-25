class_name MastWind
extends Node3D
## The gusts between the [WindMasts]: ribbons that show each before it arrives, strokes of air
## while it blows, and the lift it gives to whoever jumps with it.

## A gust begins to blow here.
signal blew(at: Vector3)

const LONG := 5.2
const TOP_LONG := 8.5
const WIDE := 0.42
const TONES: Array[Color] = [Color("f3e6c8"), Color("5fb7a8"), Color("e59a5c")]
const LINES := 3
const LINE_WIDE := 0.1
## The share of a lane that it covers.
const LINE_LONG := 0.55
const LINE_STEPS := 7

var rider := WindRider.new()

var _clock := GustClock.new()
var _seconds := 0.0
var _streamers: Array[Streamer] = []
var _strips := StripMesh.new(AABB(Vector3(-20, -2, -20), Vector3(40, 42, 40)))


func _ready() -> void:
	transform = WindMasts.place()
	add_child(_strips)
	add_child(rider)
	rider.lanes = WindMasts.lanes()
	for index in WindMasts.MASTS:
		for ribbon in 2:
			_tie(WindMasts.tip(index) + Vector3.DOWN * ribbon * 0.7, LONG - ribbon * 1.1, _flow(index), index * 2 + ribbon)
	for ribbon in 3:
		_tie(WindMasts.top() + Vector3.DOWN * ribbon * 0.55, TOP_LONG - ribbon * 1.5, _flow(0), 20 + ribbon)


func _physics_process(delta: float) -> void:
	var has_begun := _clock.advance(delta)
	rider.carry(_clock.is_blowing())
	if has_begun:
		blew.emit(to_global(WindMasts.platform(_nearest_lane())))


func _process(delta: float) -> void:
	_seconds += delta
	if not _strips.is_due():
		return
	var breeze := 0.14 + 0.16 * Wind.at(global_position).length()
	for streamer in _streamers:
		streamer.raised = maxf(_clock.raised(), breeze)
		streamer.draw(_strips, _seconds)
	if _clock.is_blowing():
		for lane in WindMasts.MASTS - 1:
			for line in LINES:
				_draw_line(lane, line)
	_strips.show_bands()


## A stroke that sweeps along with the gust, one a little after the other.
func _draw_line(lane: int, line: int) -> void:
	var head := _clock.share() * 2.0 - 0.13 * line - 0.05 * (lane % 2)
	var tail := maxf(head - LINE_LONG, 0.0)
	head = minf(head, 1.0)
	if head - tail < 0.02:
		return
	var path: PackedVector3Array = []
	for step in LINE_STEPS + 1:
		path.append(_course(lane, line, lerpf(tail, head, float(step) / LINE_STEPS)))
	WindLine.draw(_strips, path, LINE_WIDE)


func _tie(root: Vector3, long: float, flow: Vector3, number: int) -> void:
	_streamers.append(Streamer.new(root, flow, long, WIDE, TONES[number % TONES.size()], number * 1.9))


## Toward the next mast. The last one points back to the first.
static func _flow(index: int) -> Vector3:
	return ((WindMasts.platform((index + 1) % WindMasts.MASTS) - WindMasts.platform(index)) * Vector3(1, 0, 1)).normalized()


## The way the air takes from one platform to the next.
static func _course(lane: int, line: int, share: float) -> Vector3:
	var from := WindMasts.platform(lane)
	var to := WindMasts.platform(lane + 1)
	var out := (from + to).normalized() * Vector3(1, 0, 1)
	var bow := sin(PI * share)
	return from.lerp(to, share) + Vector3.UP * (0.8 + line * 0.75 + bow * 2.2 + 0.25 * sin(share * 9.0 + line * 2.0)) + out * (bow * 1.4 + (line - 1) * 1.3)


## Which lane the team is closest to, so that the gust is heard from there.
func _nearest_lane() -> int:
	if rider.team == null or rider.team.active == null:
		return 0
	var best := 0
	for lane in WindMasts.MASTS:
		var here := to_local(rider.team.active.global_position)
		if WindMasts.platform(lane).distance_to(here) < WindMasts.platform(best).distance_to(here):
			best = lane
	return best
