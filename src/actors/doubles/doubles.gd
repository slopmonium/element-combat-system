class_name Doubles
extends Node
## Hides an enemy among false copies of itself: it and they take new places around its foe, and nobody
## can see from where they stand which is which. A false one goes as soon as it is struck, and deceives whoever
## struck it. All of them go when the true one is struck, reels or falls, and after a while.

## One of them, true or false, stands here now.
signal appeared(at: Vector3)
## One of them, true or false, stands here no longer.
signal vanished(at: Vector3)

## Shots of a false one may still be flying, and refer to it.
const REMEMBERED := 3.0
## How many places it looks at to each side of where it stands.
const TRIES := 4
## How far up and down the ground may lie at a new place, in metres.
const STEP_UP := 2.0
const STEP_DOWN := 3.0

@export var actor: Actor

var definition: DoublesDefinition

var _battle: Battle
## Puts somebody into the world: gets a place, an EnemyDefinition and an emblem, gives an Actor, or null
## if there are too many already.
var _make: Callable
var _false_ones: Array[Actor] = []
var _left := 0.0


## The one that belongs to [param body], or null.
static func of(body: Node) -> Doubles:
	for child in body.get_children():
		if child is Doubles:
			return child
	return null


func setup(battle: Battle, doubles: DoublesDefinition, make: Callable) -> void:
	if doubles == null:
		return
	_battle = battle
	definition = doubles
	_make = make
	battle.divided.connect(_on_divided)
	battle.hits.went_through.connect(_on_went_through)
	battle.combatant_left.connect(_forget)
	actor.combatant.hit_taken.connect(_on_hit_taken)
	actor.staggered.connect(dispel)
	actor.fell.connect(dispel)
	set_physics_process(true)


func is_divided() -> bool:
	return not _false_ones.is_empty()


## All false ones go.
func dispel() -> void:
	for false_one in _false_ones.duplicate():
		_dismiss(false_one)


func _ready() -> void:
	set_physics_process(false)


func _exit_tree() -> void:
	dispel()


func _physics_process(delta: float) -> void:
	if is_divided():
		_left -= delta
		if _left <= 0.0:
			dispel()


func _on_divided(who: Combatant, by: AbilityDefinition) -> void:
	if who != actor.combatant:
		return
	dispel()
	var foe := _nearest_foe()
	if foe == null:
		return
	var places := _places_around(foe.position)
	places.resize(mini(places.size(), definition.count + 1))
	places.shuffle()
	if places.is_empty():
		return
	_shake_off()
	vanished.emit(actor.global_position)
	_move_to(places.pop_back(), foe)
	var falsehood := definition.falsehood_of(actor.definition as EnemyDefinition, by)
	for place in places:
		_add(place, falsehood, foe)
	_left = definition.lasting
	_set_upon()


## All of them attack one after another. The order tells nobody which one is true.
func _set_upon() -> void:
	var everyone: Array[Actor] = _false_ones.duplicate()
	everyone.append(actor)
	everyone.shuffle()
	for index in everyone.size():
		EnemyBrain.of(everyone[index]).hurry(definition.first_attack + definition.one_after_another * index)


## Nothing that was seen on it before may tell which one it is.
func _shake_off() -> void:
	actor.combatant.statuses.clear()
	actor.combatant.marks.clear()


func _move_to(place: Vector3, foe: Combatant) -> void:
	actor.abilities.interrupt()
	actor.motor.stop()
	actor.global_position = place
	actor.reset_physics_interpolation()
	actor.motor.face_now(foe.position - place)
	appeared.emit(place)


func _add(place: Vector3, falsehood: EnemyDefinition, foe: Combatant) -> void:
	var false_one: Actor = _make.call(place, falsehood, actor.combatant.emblem)
	if false_one == null:
		return
	false_one.motor.face_now(foe.position - place)
	false_one.combatant.health.current = actor.combatant.health.current
	false_one.staggered.connect(_dismiss.bind(false_one)) # it was parried
	_false_ones.append(false_one)
	appeared.emit(place)


## Free ground around [param middle], the nearest to where it stands now first.
func _places_around(middle: Vector3) -> Array[Vector3]:
	var toward := ((actor.global_position - middle) * Vector3(1, 0, 1)).normalized()
	if toward.is_zero_approx():
		toward = actor.global_basis.z
	var result: Array[Vector3] = []
	for index in TRIES * 2 + 1:
		var turns := ceili(index / 2.0) * (1 if index % 2 else -1)
		var place := middle + toward.rotated(Vector3.UP, deg_to_rad(definition.spread) * turns) * definition.distance
		if absf(definition.spread * turns) <= 180.0 and Ground.is_under(actor, place, STEP_UP, STEP_DOWN) and Ground.is_clear(actor, middle, place):
			result.append(Ground.under(actor, place, STEP_UP, STEP_DOWN))
	return result


func _nearest_foe() -> Combatant:
	var best: Combatant = null
	for foe in _battle.registry.hostile_to(actor.combatant):
		if best == null or foe.position.distance_to(actor.global_position) < best.position.distance_to(actor.global_position):
			best = foe
	return best


func _on_went_through(attacker: Combatant, victim: Combatant) -> void:
	var false_one := victim.body as Actor
	if false_one in _false_ones:
		attacker.statuses.apply(definition.deceived, actor.combatant)
		_dismiss(false_one)


func _on_hit_taken(report: HitReport) -> void:
	if is_divided() and report.kind == HitReport.Kind.HIT and not report.defeated:
		actor.stagger() # which sends the false ones away


func _dismiss(false_one: Actor) -> void:
	if not false_one in _false_ones:
		return
	_false_ones.erase(false_one)
	var is_seen := false_one.is_inside_tree() # or the whole world goes, and it as well
	if is_seen:
		vanished.emit(false_one.global_position)
	false_one.set_on_field(false)
	false_one.process_mode = Node.PROCESS_MODE_DISABLED
	_battle.leave(false_one.combatant)
	if is_seen:
		false_one.get_tree().create_timer(REMEMBERED, false).timeout.connect(false_one.queue_free)


## Somebody else took one of them away.
func _forget(who: Combatant) -> void:
	_false_ones.erase(who.body as Actor)
