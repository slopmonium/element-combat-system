class_name FlameCarrier
extends RoomDevice
## The flame that the team carries through a room, over the head of whoever is on the field.

signal carried(at: Vector3)

const OVER_HEAD := 0.35
## Faster than this share of an ordinary walk is running.
const RUN := 1.2

var life := FlameLife.new()

var _plan: RoomPlan
var _flame: FlameLook


func _init(plan: RoomPlan, color: Color) -> void:
	_plan = plan
	_flame = FlameLook.new(color, 11.0, LampStrength.of(9.0))
	_flame.hide()
	add_child(_flame)


func take() -> void:
	life.light()


func _physics_process(delta: float) -> void:
	var at := walker()
	_flame.visible = life.is_burning() and at.is_finite()
	if not _flame.visible:
		return
	var body := team.active
	var tile := _plan.at(_plan.tile_under(at))
	life.advance(delta, body.motor.walk_speed() > body.definition.move_speed * RUN, tile == RoomFittings.DRAUGHT, tile == RoomFittings.NICHE)
	if not _plan.contains(at):
		life.left = 0.0
	if not life.is_burning():
		happened.emit(Deed.OUT, body.global_position)
		return
	_flame.size = 0.35 + 0.65 * life.left
	_flame.position = at + Vector3.UP * (body.combatant.stature() + OVER_HEAD)
	carried.emit(body.global_position)
