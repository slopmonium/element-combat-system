class_name FireVent
extends RoomDevice
## A grate in the floor out of which fire comes in a steady rhythm. It glows before it does.

const SHARE := 0.045
## Seconds between two times that the same fire hurts.
const TICK := 0.4
const FIRE := Color("ff7a2a")
const GLOW := Color("ffc36a")
const REACH := Vector3(RootsPlan.TILE / 2.0, 2.6, RootsPlan.TILE / 2.0)

## Asked for the time, so that all vents of a room keep the same beat.
var clock: Callable

var _row: String
var _skin := GlowSkin.new(FIRE, 0.0)
var _phase := VentRhythm.Phase.RESTING
var _until_tick := 0.0


func _init(row: String, seconds: Callable) -> void:
	_row = row
	clock = seconds
	var bars := PartMesh.new()
	for index in 5:
		bars.box(Vector3(1.7, 0.05, 0.16), Color.WHITE, Vector3(0, 0.03, (index - 2) * 0.34))
	add_child(seen(bars.mesh(), _skin.material))


func _physics_process(delta: float) -> void:
	var phase := VentRhythm.phase(_row, clock.call())
	if phase != _phase:
		_phase = phase
		_enter(phase)
	if phase != VentRhythm.Phase.BURNING:
		return
	_until_tick -= delta
	if _until_tick <= 0.0:
		_until_tick = TICK
		for victim in those_within(REACH):
			Trap.hurt(battle, victim, SHARE)


func _enter(phase: VentRhythm.Phase) -> void:
	match phase:
		VentRhythm.Phase.WARNING:
			_skin.turn(1.3, self, VentRhythm.WARNING)
		VentRhythm.Phase.BURNING:
			_until_tick = 0.0
			tell(Deed.FIRE)
		VentRhythm.Phase.RESTING:
			_skin.turn(0.0, self, 0.6)
