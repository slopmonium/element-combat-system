class_name Camp
extends RefCounted
## Who is left of a camp. Nobody comes back before the team leaves the island.

## The last of them fell.
signal cleared

var emblem: Emblem.Id
var middle: Vector3
## Those who were not defeated yet, whether they are out or not.
var left: Array[Inhabitant] = []

## Where they were called to. INF while they keep to their camp.
var _called_to := Vector3.INF


func _init(land: Emblem.Id, definition: CampDefinition) -> void:
	emblem = land
	middle = _on_ground(definition.at)
	for member in definition.members:
		var who := Inhabitant.new(_settled(member, definition), land, _on_ground(definition.at + member.offset) + Vector3.UP * (member.up + 0.15))
		who.toward = middle
		who.fell.connect(_on_fell.bind(who))
		left.append(who)


func is_cleared() -> bool:
	return left.is_empty()


func count_out() -> int:
	return left.filter(func(who: Inhabitant) -> bool: return who.brain != null).size()


## The next one who should come out, or null if everybody is there.
func next_missing() -> Inhabitant:
	for who in left:
		if who.brain == null:
			return who
	return null


## How far away [param walker] is, seen from above, from where they live or were called to.
func away(walker: Vector3) -> float:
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


func calm_down() -> void:
	_called_to = Vector3.INF


func _on_fell(who: Inhabitant) -> void:
	left.erase(who)
	if is_cleared():
		cleared.emit()


func _on_ground(at: Vector2) -> Vector3:
	return CommonsStonework.on_ground(CommonsPlan.spot(emblem, at.x, at.y))


## The same kind of foe, but one who keeps to the camp.
static func _settled(member: CampMember, camp: CampDefinition) -> EnemyDefinition:
	var result := member.definition.duplicate() as EnemyDefinition
	result.pastime = member.pastime
	if member.rally_chance >= 0.0:
		result.rally_chance = member.rally_chance
	result.notice_range = camp.notice
	result.leash = camp.leash
	result.roam_radius = camp.roam
	return result
