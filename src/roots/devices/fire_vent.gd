class_name FireVent
extends RoomDevice
## A grate in the floor out of which fire comes in a steady rhythm. It glows before it does.

## Whoever runs through a row without waiting loses about a fifth of their health.
const SHARE := 0.09
## Seconds between two times that the same fire hurts.
const TICK := 0.4
const FIRE := Color("ff7a2a")
const GLOW := Color("ffc36a")
const HIGH := 2.6
## How much the grate shines between two fires.
const SMOULDER := 0.1
## Seconds in which the fire shoots up, and in which it dies down.
const RISES := 0.22
const FALLS := 0.4

## Asked for the time, so that all vents of a room keep the same beat.
var clock: Callable

var _row: String
var _half: Vector3
var _skin := GlowSkin.new(FIRE, SMOULDER)
var _fire: MeshInstance3D
var _phase := VentRhythm.Phase.RESTING
var _until_tick := 0.0


## [param size] in metres.
func _init(row: String, seconds: Callable, size: Vector2) -> void:
	_row = row
	_skin.material.albedo_color = Portcullis.IRON.darkened(0.55) # or torchlight alone makes it look hot
	_half = Vector3(size.x / 2.0, HIGH, size.y / 2.0)
	clock = seconds
	var bars := PartMesh.new()
	var count := roundi(size.y / 0.4)
	for index in count:
		bars.box(Vector3(size.x - 0.3, 0.05, 0.16), Color.WHITE, Vector3(0, 0.03, (index - (count - 1) / 2.0) * (size.y - 0.3) / count))
	add_child(seen(bars.mesh(), _skin.material))
	_fire = seen(FireCards.field(size - Vector2.ONE * 0.3, HIGH * 1.35), FireCards.paint(FIRE))
	_fire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_blaze(0.0)
	add_child(_fire)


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
		for victim in those_within(_half):
			Trap.hurt(battle, victim, SHARE)


func _enter(phase: VentRhythm.Phase) -> void:
	match phase:
		VentRhythm.Phase.WARNING:
			_skin.turn(1.3, self, VentRhythm.WARNING)
		VentRhythm.Phase.BURNING:
			_until_tick = 0.0
			tell(Deed.FIRE)
			create_tween().tween_method(_blaze, 0.0, 1.0, RISES).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		VentRhythm.Phase.RESTING:
			_skin.turn(SMOULDER, self, 0.6)
			create_tween().tween_method(_blaze, 1.0, 0.0, FALLS).set_ease(Tween.EASE_IN)


func _blaze(share: float) -> void:
	_fire.visible = share > 0.01
	(_fire.material_override as ShaderMaterial).set_shader_parameter(&"rage", share)
