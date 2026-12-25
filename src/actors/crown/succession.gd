class_name Succession
extends Node3D
## Decides whose the crown is. It falls off whoever reels, and the nearest heir runs for it. Their
## foe can be faster: then the whole team is stronger for a while, and all heirs go after it.

signal crown_made(crown: Crown)
## Whoever wears it calls the others, and tells them to strike.
signal summoned(wearer: Actor, others: Array[Actor])
signal unleashed(wearer: Actor)

const GRASPED := &"crown_grasped"
const DONNED := &"crown_donned"
const FETCHING_PACE := 1.25
## How far from the crown an heir stops, as a share of its height, so that its hand comes down on it.
const ARM := 0.34
const SECONDS_TO_GROW := 0.5
## Seconds that a crown lies out of reach of heirs who are at peace, until one of them has it again.
const FORGOTTEN := 12.0

var crown: Crown # null while there are no heirs

var _battle: Battle
var _heirs: Heirs
var _orders: RoyalOrders
var _quarrel: Quarrel
var _fetching: Actor


func setup(battle: Battle) -> void:
	_battle = battle
	battle.combatant_left.connect(_on_left)
	battle.sign_given.connect(_on_sign)


## Takes note of an enemy who has just come. The first heir wears the crown.
func welcome(enemy: Actor) -> void:
	var claim := Heirs.claim_of(enemy)
	if claim == null:
		return
	if crown and _heirs.living.is_empty():
		_end() # the one before belongs to those who are gone
	if crown == null:
		_begin(claim.crown)
	_heirs.add(enemy)
	if _heirs.living.size() == 1 and crown.bearer == null:
		_enthrone(enemy)


func _begin(definition: CrownDefinition) -> void:
	_heirs = Heirs.new(definition.inheritance)
	_heirs.shaken.connect(_on_shaken)
	_heirs.fell.connect(_let_fall)
	_quarrel = Quarrel.new(_heirs)
	_orders = RoyalOrders.new(_battle, _heirs, definition)
	_orders.summoned.connect(summoned.emit)
	_orders.unleashed.connect(unleashed.emit)
	crown = Crown.new(definition)
	add_child(crown)
	crown_made.emit(crown)


func _physics_process(delta: float) -> void:
	if crown == null:
		return
	match crown.place:
		Crown.Spot.WORN:
			_orders.advance(crown.bearer.body as Actor, delta)
			_quarrel.advance(crown.bearer.body as Actor, delta)
		Crown.Spot.ROLLING:
			_send_nearest()
		Crown.Spot.LYING:
			_send_nearest()
			_look_for_thief()
			if _heirs.living.is_empty() and crown.since > crown.definition.fading:
				_end()
			elif crown.place == Crown.Spot.LYING and crown.since > FORGOTTEN and _quarrel.is_on():
				_enthrone(_heirs.living[0])
		Crown.Spot.STOLEN:
			_mind_thief()


func _send_nearest() -> void:
	var nearest := _heirs.nearest_to(crown.goal)
	if _fetching and is_instance_valid(_fetching) and _fetching in _heirs.able():
		return # whoever is on the way stays on it, or two of them would keep turning around
	_call_back()
	if nearest:
		_fetching = nearest
		EnemyBrain.of(nearest).duty = FetchDuty.new(crown, Heirs.claim_of(nearest).taking, FETCHING_PACE, nearest.combatant.height * ARM)


func _call_back() -> void:
	if _fetching and is_instance_valid(_fetching):
		EnemyBrain.of(_fetching).duty = null
	_fetching = null


func _on_sign(who: Combatant, title: StringName) -> void:
	var heir := who.body as Actor
	if crown == null or not heir in _heirs.living:
		return
	match title:
		GRASPED:
			if crown.place == Crown.Spot.LYING:
				crown.give_to(who, Crown.Spot.CARRIED)
				heir.abilities.current.ended.connect(_on_taking_ended.bind(heir), CONNECT_ONE_SHOT)
		DONNED:
			if crown.place == Crown.Spot.CARRIED and crown.bearer == who:
				_enthrone(heir)
		RoyalOrders.STRIKE:
			if crown.place == Crown.Spot.WORN and crown.bearer == who:
				_orders.carry_out(heir)
		Quarrel.CHALLENGE:
			if crown.place == Crown.Spot.WORN and crown.bearer != who:
				(crown.bearer.body as Actor).stagger()


func _on_taking_ended(heir: Actor) -> void:
	if crown and crown.place == Crown.Spot.CARRIED:
		_let_fall(heir)


func _enthrone(heir: Actor) -> void:
	_call_back()
	crown.give_to(heir.combatant, Crown.Spot.WORN)
	heir.combatant.shaken_by = crown.definition.shaken_by
	heir.combatant.statuses.apply(crown.definition.worn, heir.combatant)
	heir.grow(crown.definition.growth, SECONDS_TO_GROW)


func _dethrone(heir: Actor) -> void:
	heir.combatant.shaken_by = {}
	heir.combatant.statuses.remove(crown.definition.worn.id)
	heir.grow(1.0, SECONDS_TO_GROW)


## The last one keeps it, whatever happens.
func _on_shaken(heir: Actor) -> void:
	if _heirs.living.size() > 1:
		_let_fall(heir)


func _let_fall(heir: Actor) -> void:
	if crown.bearer != heir.combatant:
		return
	if crown.place == Crown.Spot.WORN:
		_dethrone(heir)
	_roll_from(heir.combatant, crown.definition.head_start)


func _roll_from(who: Combatant, head_start: float) -> void:
	_call_back()
	var foe := null if _quarrel.is_on() else _foe()
	var heirs: Array[Vector3] = []
	heirs.assign(_heirs.able().map(func(heir: Actor) -> Vector3: return heir.global_position))
	var from := who.position
	var goal := CrownCourse.find(self, from, crown.definition.way, foe.position if foe else from, heirs, head_start)
	crown.roll(from, who.height, goal)


## Their foe who stands on the field, or null.
func _foe() -> Combatant:
	for fighter in _battle.registry.all():
		if fighter.faction == Faction.Id.PLAYER and fighter.on_field and fighter.is_alive():
			return fighter
	return null


func _look_for_thief() -> void:
	var foe := _foe()
	if foe == null or foe.helpless or _heirs.living.is_empty() or absf(foe.position.y - crown.goal.y) > crown.definition.reach or CombatantRegistry.flat_distance(foe.position, crown.goal) > crown.definition.reach:
		return
	if _fetching and is_instance_valid(_fetching):
		_fetching.abilities.interrupt()
	_call_back()
	crown.give_to(foe, Crown.Spot.STOLEN)
	for fighter in _battle.registry.all():
		if fighter.faction == foe.faction and fighter.is_alive():
			fighter.statuses.apply(crown.definition.stolen, foe)
	for heir in _heirs.living:
		heir.combatant.statuses.apply(crown.definition.robbed, heir.combatant)
		EnemyBrain.of(heir).impatient = true
		EnemyBrain.of(heir).provoke()


## The crown goes with whoever of them is on the field, until its time is over or somebody makes them reel.
func _mind_thief() -> void:
	var foe := _foe()
	if foe:
		crown.bearer = foe
	if foe == null or foe.helpless or crown.since >= crown.definition.stolen.duration:
		_take_back()


func _give_up_powers() -> void:
	for fighter in _battle.registry.all():
		fighter.statuses.remove(crown.definition.stolen.id)
	for heir in _heirs.living:
		heir.combatant.statuses.remove(crown.definition.robbed.id)
		EnemyBrain.of(heir).impatient = false


func _take_back() -> void:
	_give_up_powers()
	_roll_from(crown.bearer, crown.definition.return_start)


func _on_left(who: Combatant) -> void:
	if crown == null:
		return
	_heirs.dismiss(who)
	if who != crown.bearer:
		return
	if _heirs.living.is_empty():
		_end()
	elif crown.place == Crown.Spot.STOLEN:
		_take_back()
	else:
		_let_fall(who.body as Actor)


func _end() -> void:
	_give_up_powers()
	crown.vanish()
	crown.queue_free()
	crown = null
