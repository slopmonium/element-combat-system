class_name WagonCrew
extends RefCounted
## Those who belong to one wagon: who rides on it, and who walks beside it. Once it stands still
## they all fight on foot.

## How high above its deck a berth lies from which one rides.
const ON_DECK := 0.6
const HOP := Vector3(3.6, 6.5, 0.0)

var wagon: CaravanWagon

var _people: Array[Inhabitant] = []


func _init(of: CaravanWagon) -> void:
	wagon = of
	wagon.halted.connect(_get_off)


func take_in(who: Inhabitant, member: CampMember) -> void:
	var berth := Node3D.new()
	berth.position = Vector3(member.offset.x, member.up, member.offset.y)
	wagon.add_child(berth)
	who.berth = berth
	who.definition.stays = _rides(who)
	_people.append(who)
	who.fell.connect(func() -> void:
		_people.erase(who)
		if _people.is_empty():
			wagon.give_up())


func is_empty() -> bool:
	return _people.is_empty()


func is_roused() -> bool:
	return _people.any(func(who: Inhabitant) -> bool: return who.brain and not who.brain.actor.combatant.calm)


## Everybody gets on again. Nobody of them may be out.
func set_off() -> void:
	for who in _people:
		who.definition.stays = _rides(who)
	wagon.mend()


func _get_off() -> void:
	for who in _people:
		who.definition.stays = false
		if who.brain == null:
			continue
		who.brain.territory.leave_berth()
		if _rides(who):
			who.brain.actor.motor.push(wagon.global_basis.orthonormalized() * HOP)


static func _rides(who: Inhabitant) -> bool:
	return who.berth.position.y > ON_DECK
