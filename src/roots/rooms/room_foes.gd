class_name RoomFoes
extends RefCounted
## Who lives in a room. They come when the team is near and are taken away when it is far, and whoever
## fell stays away until the wing begins anew.

signal called_up(who: Inhabitant)
signal sent_home(who: Inhabitant)
signal cleared

const NOTICE := 11.0
const LEASH := 15.0

var left: Array[Inhabitant] = []

var _beasts: Array[Inhabitant] = []
var _definition: RoomDefinition
var _wing: WingDefinition
var _place: Transform3D
var _half: Vector2
var _is_out := false


## [param place] is where the middle of the room is in the world.
func _init(definition: RoomDefinition, wing: WingDefinition, place: Transform3D) -> void:
	_definition = definition
	_wing = wing
	_place = place
	var plan := definition.plan()
	_half = plan.half()
	for tile in plan.tiles_of(RoomFittings.FOES):
		var who := _settled(definition.foes[int(plan.at(tile)) - 1], place * plan.spot(tile))
		left.append(who)
		who.fell.connect(func() -> void:
			left.erase(who)
			if left.is_empty():
				cleared.emit())


func call_up() -> void:
	if _is_out:
		return
	_is_out = true
	for who in left:
		called_up.emit(who)


func send_home() -> void:
	if not _is_out:
		return
	_is_out = false
	for who in left + _beasts:
		sent_home.emit(who)
	_beasts.clear()


## Something was woken that belongs to nobody's duty. Only one at a time.
func let_loose() -> void:
	if _definition.beast == null or not _beasts.is_empty():
		return
	var beast := _settled(_definition.beast, _place.origin)
	_beasts.append(beast)
	beast.fell.connect(func() -> void: _beasts.erase(beast))
	called_up.emit(beast)


func _settled(foe: RoomFoe, at: Vector3) -> Inhabitant:
	var kind := foe.definition.duplicate() as EnemyDefinition
	kind.notice_range = NOTICE
	kind.leash = LEASH
	kind.roam_radius = 1.5
	var who := Inhabitant.new(kind, _wing.emblem_of(foe), at)
	who.middle = _place.origin
	who.watch = RoomWatch.new(_place, _half) # one for each, or all of them would come at once
	who.feuds = true
	return who
