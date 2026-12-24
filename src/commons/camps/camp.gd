class_name Camp
extends RefCounted
## Who is left of a camp. Nobody comes back before the team leaves the island.

## The last of them fell.
signal cleared

var emblem: Emblem.Id
var middle: Vector3
## Those who were not defeated yet, whether they are out or not.
var left: Array[Inhabitant] = []


func _init(land: Emblem.Id, definition: CampDefinition) -> void:
	emblem = land
	middle = _on_ground(definition.at)
	var kinds: Dictionary[EnemyDefinition, EnemyDefinition] = {}
	for member in definition.members:
		if not kinds.has(member.definition):
			kinds[member.definition] = _settled(member.definition, definition)
		var who := Inhabitant.new(kinds[member.definition], land, _on_ground(definition.at + member.offset) + Vector3.UP * 0.15)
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


func _on_fell(who: Inhabitant) -> void:
	left.erase(who)
	if is_cleared():
		cleared.emit()


func _on_ground(at: Vector2) -> Vector3:
	return CommonsStonework.on_ground(CommonsPlan.spot(emblem, at.x, at.y))


## The same kind of foe, but one who keeps to the camp.
static func _settled(kind: EnemyDefinition, camp: CampDefinition) -> EnemyDefinition:
	var result := kind.duplicate() as EnemyDefinition
	result.notice_range = camp.notice
	result.leash = camp.leash
	result.roam_radius = camp.roam
	return result
