class_name PitWatch
extends RoomDevice
## Knows who fell into a pit of a room. The team is put back where the floor was firm last, and pays
## for it. Foes do not come back.

const DEPTH := -4.5
const SHARE := 0.08

var plan: RoomPlan

var _firm := Vector3.INF
var _brink: Brink


func _init(of: RoomPlan) -> void:
	plan = of


func _physics_process(_delta: float) -> void:
	if team.active and (_brink == null or not _brink.is_for(team.active)):
		_brink = Brink.new(team.active, _is_open_at)
	_catch_walker()
	for victim in battle.registry.all():
		var at := to_local(victim.position)
		if victim.faction == Faction.Id.ENEMY and victim.is_alive() and at.y < DEPTH and plan.contains(at):
			happened.emit(Deed.FALL, victim.position)
			Trap.hurt(battle, victim, 1.5)


## Whether there is a pit, or a tile that has just gone.
func _is_open_at(place: Vector3) -> bool:
	return plan.contains(to_local(place)) and not Ground.is_under(self, place, 0.5, 1.5)


func _catch_walker() -> void:
	var at := walker()
	if not at.is_finite() or not plan.contains(at):
		return
	if at.y < DEPTH:
		_put_back()
	elif absf(at.y) < 0.4 and team.active.motor.is_grounded() and plan.is_firm(plan.tile_under(at)):
		_firm = plan.spot(plan.tile_under(at))


func _put_back() -> void:
	var walker_body := team.active
	happened.emit(Deed.FALL, walker_body.global_position)
	walker_body.motor.stop()
	walker_body.global_position = to_global(_firm if _firm.is_finite() else _any_firm()) + Vector3.UP * 0.1
	walker_body.reset_physics_interpolation()
	Trap.hurt(battle, walker_body.combatant, SHARE)


func _any_firm() -> Vector3:
	return plan.spots_of(RoomPlan.FLOOR)[0]
