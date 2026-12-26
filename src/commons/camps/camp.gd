class_name Camp
extends RefCounted
## Who is left of a camp. Nobody comes back before the team leaves the island.

## The last of them fell.
signal cleared
## They have somebody against them now, or nobody any more. Only of those who keep watch
## together.
signal alarmed(is_alarmed: bool)
## Nobody is anywhere near any more.
signal slept

var emblem: Emblem.Id
var middle: Vector3
## Those who were not defeated yet, whether they are out or not.
var left: Array[Inhabitant] = []

## Whether they live beside the emblems' quarrel, see [CampDefinition].
var is_apart: bool
## What they travel with, wherever that is by now. Empty for those who stay in one place.
var wagons: Array[Node3D] = []

## Where they were called to. INF while they keep to their camp.
var _called_to := Vector3.INF
var _watch: Watch
## Those who only look like somebody, whether they are out or not.
var _hollow: Array[Inhabitant] = []


func _init(land: Emblem.Id, definition: CampDefinition) -> void:
	emblem = land
	middle = _on_ground(definition.at)
	is_apart = definition.is_apart
	_watch = _make_watch(definition)
	var line := Formation.new() if definition.in_line else null
	var masquerade := _make_masquerade(definition)
	var kin := _make_kinship(definition)
	for member in definition.members:
		var who := Inhabitant.new(_settled(member, definition), land, _on_ground(definition.at + member.offset) + Vector3.UP * (member.up + 0.15))
		who.middle = middle
		who.toward = _outlook(definition, who.at)
		who.watch = _watch
		who.line = line
		who.leads = member.leads
		who.masquerade = masquerade
		who.kin = kin
		who.keeps_kin = member.keeps_kin
		if member.hollow:
			_hollow.append(who)
		who.fell.connect(_on_fell.bind(who))
		left.append(who)


## Whoever only looks like somebody holds no camp.
func is_cleared() -> bool:
	return left.all(func(who: Inhabitant) -> bool: return who in _hollow)


## The middles of the bodies of those who are out.
func hearts() -> PackedVector3Array:
	var result := PackedVector3Array()
	for who in left:
		if who.brain:
			result.append(who.brain.actor.combatant.heart)
	return result


## Whether one of this kind is left there.
func is_home_of(kind: StringName) -> bool:
	return left.any(func(who: Inhabitant) -> bool: return who.definition.id == kind)


func count_out() -> int:
	return left.filter(func(who: Inhabitant) -> bool: return who.brain != null).size()


## The next one who should come out, or null if everybody is there.
func next_missing() -> Inhabitant:
	if is_cleared():
		return null
	for who in left:
		if who.brain == null:
			return who
	return null


## How far away [param walker] is, seen from above, from where they live or were called to.
func away(walker: Vector3) -> float:
	if not wagons.is_empty():
		return wagons.map(func(wagon: Node3D) -> float: return CombatantRegistry.flat_distance(wagon.global_position, walker)).min()
	var from_home := CombatantRegistry.flat_distance(middle, walker)
	return from_home if _called_to == Vector3.INF else minf(from_home, CombatantRegistry.flat_distance(_called_to, walker))


## Everyone runs to [param at], and stays there until they go home unseen.
func call_to(at: Vector3) -> void:
	_called_to = at
	for who in left:
		send(who)


## Tells one who is out where the others were called to.
func send(who: Inhabitant) -> void:
	if who.brain and _called_to != Vector3.INF:
		who.brain.territory.call_to(_called_to + (who.at - middle) * Vector3(0.5, 0, 0.5))


## Whether none of them has anybody against them.
func is_calm() -> bool:
	return left.all(func(who: Inhabitant) -> bool: return who.brain == null or who.brain.actor.combatant.calm)


## They were defeated earlier in this visit.
func stay_away() -> void:
	for who in left.filter(func(one: Inhabitant) -> bool: return one not in _hollow):
		who.fell.emit()


func calm_down() -> void:
	_called_to = Vector3.INF
	if _watch:
		_watch.calm_down()
	_fill_up()


func _on_fell(who: Inhabitant) -> void:
	left.erase(who)
	who.brain = null
	if is_cleared() and who not in _hollow:
		cleared.emit()


## All the hollow ones come back, as long as there is somebody to hide.
func _fill_up() -> void:
	for who in _hollow:
		if who not in left and not is_cleared():
			left.append(who)


func _make_masquerade(definition: CampDefinition) -> Masquerade:
	var hollow := _hollow_in(definition)
	if hollow == 0:
		return null
	var masquerade := Masquerade.new(hollow, definition.leavings)
	masquerade.thinned.connect(_fill_up)
	return masquerade


## Only those who stand together, hear, hide, or have a border or a line keep watch together.
func _make_watch(definition: CampDefinition) -> Watch:
	if definition.border == INF and not definition.stands_together and not definition.in_line and not definition.by_ear and _hollow_in(definition) == 0:
		return null
	var watch := Watch.new()
	if definition.border != INF:
		var out := Emblem.direction(emblem)
		watch.draw_border(_on_ground(Vector2(0, definition.border)), Vector3(out.x, 0, out.y), definition.keeps_behind)
	watch.changed.connect(alarmed.emit)
	return watch


static func _make_kinship(definition: CampDefinition) -> Kinship:
	return Kinship.new() if definition.members.any(func(member: CampMember) -> bool: return member.keeps_kin) else null


static func _hollow_in(definition: CampDefinition) -> int:
	return definition.members.filter(func(member: CampMember) -> bool: return member.hollow).size()


func _outlook(definition: CampDefinition, at: Vector3) -> Vector3:
	if definition.outlook.is_zero_approx():
		return middle
	var way := CommonsPlan.spot(emblem, definition.outlook.x, definition.outlook.y).normalized() * 10.0
	return at + Vector3(way.x, 0, way.y)


func _on_ground(at: Vector2) -> Vector3:
	return CommonsStonework.on_ground(CommonsPlan.spot(emblem, at.x, at.y))


## The same kind of foe, but one who keeps to the camp.
static func _settled(member: CampMember, camp: CampDefinition) -> EnemyDefinition:
	var result := member.definition.duplicate() as EnemyDefinition
	result.pastime = member.pastime
	result.pastime_beat = member.pastime_beat
	result.pastime_pause = member.pastime_pause
	if member.rally_chance >= 0.0:
		result.rally_chance = member.rally_chance
	result.notice_range = camp.notice
	result.leash = camp.leash
	result.roam_radius = camp.roam
	result.by_ear = camp.by_ear
	result.hollow = member.hollow
	result.of_paper = member.hollow
	result.sleep = member.sleep
	result.habit = member.habit
	result.stays = member.keeps_kin
	result.duck = camp.duck
	return result
