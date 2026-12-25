class_name NightVisits
extends Node3D
## Somebody goes to the pool while nobody is looking, and leaves fresh prints: once the team has
## been at their den, left them in peace, and is far away from both.

const LAND := Emblem.Id.FANG
## Within so many metres of the den the team has been there.
const AT_DEN := 20.0
## So far from the pool and from the den nobody sees them go.
const FAR := Vector2(62.0, 40.0)

var team: Team
## Those who live in the den.
var camp: Camp

var _prints: Array[Node3D] = []
var _count := 0
var _was_there := false


func _ready() -> void:
	for land in LandDefinition.all():
		for trail in land.trails:
			if trail.visit > 0:
				_prints.append(_pressed(land.emblem, trail))
	_prints.sort_custom(func(one: Node3D, other: Node3D) -> bool: return one.get_meta(&"visit") < other.get_meta(&"visit"))


func _physics_process(_delta: float) -> void:
	if team and team.active and camp:
		look_from(team.active.global_position)


## How often they have been at the pool.
func count() -> int:
	return _count


func look_from(walker: Vector3) -> void:
	if _count == _prints.size() or camp.is_cleared():
		return
	var from_den := camp.away(walker)
	if from_den < AT_DEN:
		_was_there = true
	elif _was_there and from_den > FAR.y and CombatantRegistry.flat_distance(PoolBed.middle(), walker) > FAR.x and camp.is_calm():
		_was_there = false
		_prints[_count].show()
		_count += 1


func _pressed(land: Emblem.Id, trail: Trail) -> Node3D:
	var prints := Node3D.new()
	prints.set_meta(&"visit", trail.visit)
	prints.hide()
	add_child(prints)
	Stonework.show(prints, "commons_visit_%d" % trail.visit, Stonework.once(func(m: Masonry) -> void:
		m.up_close(TrackLayer.lay.bind(m, land, trail, TrackLayer.WET))), WorldMaterial.stone(0.0))
	return prints
