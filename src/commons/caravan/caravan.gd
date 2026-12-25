class_name Caravan
extends Node3D
## Wagons that never stay: they roll around the island on the ring road, one behind the other.
## Whoever attacks them only makes them faster, until their wheels are broken.

const WAGONS := 3
## Metres a second, while nobody bothers them, while somebody does, and to catch up.
const ROLL := 1.8
const RUSH := 3.5
const CATCHING_UP := 1.6
const HANGING_BACK := 0.55
## Metres from one wagon to the next, and how exactly they keep to it.
const APART := 9.0
const SLACK := 1.0
## How far outside they pass a wagon that stands in the way, and how long before it they begin.
const SWERVE := 3.3
const LOOKING_AHEAD := 11.0
const PASSING := 5.5

var _camp: Camp
var _crews: Array[WagonCrew] = []


func _init(camp: Camp, definition: CampDefinition) -> void:
	_camp = camp
	var start := RingRoad.along(Vector2(camp.middle.x, camp.middle.z))
	for number in WAGONS:
		var wagon := CaravanWagon.new(number, fposmod(start - number * APART, RingRoad.LONG))
		add_child(wagon)
		_crews.append(WagonCrew.new(wagon))
	for index in definition.members.size():
		var member := definition.members[index]
		_crews[member.wagon].take_in(camp.left[index], member)
	camp.wagons.assign(wagons())
	camp.slept.connect(_set_off)


func wagons() -> Array[CaravanWagon]:
	var result: Array[CaravanWagon] = []
	for crew in _crews:
		result.append(crew.wagon)
	return result


func _physics_process(delta: float) -> void:
	var rolling := _crews.filter(func(crew: WagonCrew) -> bool: return crew.wagon.is_rolling())
	var pace := RUSH if rolling.any(func(crew: WagonCrew) -> bool: return crew.is_roused()) else ROLL
	for index in rolling.size():
		var wagon: CaravanWagon = rolling[index].wagon
		var wanted := pace
		if index > 0:
			var gap := RingRoad.between(wagon.along, rolling[index - 1].wagon.along)
			if gap < 0.0 or gap > APART + SLACK:
				wanted *= CATCHING_UP
			elif gap < APART - SLACK:
				wanted *= HANGING_BACK
		wagon.roll(wanted, _swerve_of(wagon), delta)
	for crew in _crews:
		if not crew.wagon.is_rolling():
			crew.wagon.roll(0.0, crew.wagon.aside, delta)


## How far outside it has to roll so that it gets past those that stand still.
func _swerve_of(wagon: CaravanWagon) -> float:
	for crew in _crews:
		if crew.wagon != wagon and not crew.wagon.is_rolling():
			var away := RingRoad.between(wagon.along, crew.wagon.along)
			if away < LOOKING_AHEAD and away > -PASSING:
				return SWERVE - crew.wagon.aside if crew.wagon.aside > 1.0 else crew.wagon.aside + SWERVE
	return 0.0


## Nobody is near, so whoever is left repairs what they have.
func _set_off() -> void:
	for crew in _crews:
		if not crew.is_empty() and not crew.wagon.is_rolling():
			crew.set_off()
