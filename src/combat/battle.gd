class_name Battle
extends Node3D
## One fight: assembles the rule services and is the hub that visuals and UI listen to.

signal combatant_joined(combatant: Combatant)
signal combatant_left(combatant: Combatant)
signal attack_swung(attacker: Combatant, hit: HitDefinition, origin: Vector3, forward: Vector3)
signal projectile_launched(projectile: Projectile)
signal field_placed(field: LingeringField)
signal pack_called(pack: HuntingPack)
signal onslaught_begun(onslaught: Onslaught)
signal lobbed(lob: Lob)
signal fuse_lit(fuse: Fuse)
signal detonated(by: Combatant, blast: BlastDefinition, at: Vector3)
## Somebody wants to hide among false copies of itself, by this ability.
signal divided(who: Combatant, by: AbilityDefinition)
signal rallied(combatant: Combatant)
## Somebody has got this far with something. See [SignCue].
signal sign_given(who: Combatant, title: StringName)
signal parried(by: Combatant, attacker: Combatant)

## How much higher the ground may be where a lingering area lies than whoever leaves it there.
const UPHILL := 2.5

var rules := BattleRules.from_data()
var registry := CombatantRegistry.new()
var scheduler := Scheduler.new()
var compass := Compass.new(rules.tuning)
## Where nobody fights.
var truce := Truce.new()
var dealer := DamageDealer.new(truce)
var reactions := ReactionResolver.new(
	rules.reactions, compass, rules.tuning.reaction_push, dealer, registry, scheduler
)
var hits := HitResolver.new(registry, dealer, HitPerks.new(dealer, scheduler), reactions, truce)

var _shared_pain := SharedPain.new(dealer, registry)
var _law_enforcer := LawEnforcer.new(compass, rules.laws, registry)


func _physics_process(delta: float) -> void:
	scheduler.advance(delta)
	compass.advance(delta)


func join(combatant: Combatant) -> void:
	registry.add(combatant)
	_law_enforcer.enforce_on(combatant)
	combatant.emblem_changed.connect(_law_enforcer.enforce_on.bind(combatant))
	combatant.statuses.ticked.connect(_on_status_ticked.bind(combatant))
	combatant_joined.emit(combatant)


func leave(combatant: Combatant) -> void:
	registry.remove(combatant)
	combatant_left.emit(combatant)


## An attack swung from where the attacker stands.
func swing(attacker: Combatant, hit: HitDefinition, forward: Vector3) -> Array[HitReport]:
	var origin := attacker.position
	hit = hit.grown(attacker.growth)
	attack_swung.emit(attacker, hit, origin, forward)
	return hits.strike(attacker, hit, origin, forward)


func shoot(
	shooter: Combatant, shot: ProjectileDefinition, from: Vector3, direction: Vector3, target: Combatant
) -> void:
	var projectile := Projectile.new()
	projectile.launch(self, shooter, shot, direction, target)
	add_child(projectile)
	projectile.global_position = from
	projectile_launched.emit(projectile)


## It lies on the ground, however high [param at] is above it.
func place_field(creator: Combatant, definition: LingeringFieldDefinition, at: Vector3) -> void:
	var field := LingeringField.new()
	field.begin(self, creator, definition)
	add_child(field)
	field.global_position = Ground.under(field, at, UPHILL)
	field_placed.emit(field)


## Whoever calls a pack while an earlier one of theirs is out sends that one home.
func call_pack(caller: Combatant, definition: PackDefinition, ahead: Vector3) -> void:
	for child in get_children():
		if child is HuntingPack and (child as HuntingPack).caller == caller:
			(child as HuntingPack).leave()
	var pack := HuntingPack.new()
	pack.begin(self, caller, definition, ahead)
	add_child(pack)
	pack_called.emit(pack)


func fields_near(at: Vector3, reach: float) -> Array[LingeringField]:
	var result: Array[LingeringField] = []
	for child in get_children():
		if child is LingeringField and CombatantRegistry.flat_distance((child as LingeringField).global_position, at) < reach:
			result.append(child)
	return result


## Begins a strike that goes on until its time is over or somebody stops it.
func unleash(attacker: Combatant, definition: OnslaughtDefinition, aim: Vector3) -> Onslaught:
	var onslaught := Onslaught.new()
	onslaught.begin(self, attacker, definition, aim)
	add_child(onslaught)
	onslaught_begun.emit(onslaught)
	return onslaught


## Throws something in an arc that goes off where it lands.
func lob(thrower: Combatant, definition: LobDefinition, from: Vector3, to: Vector3) -> void:
	var thrown := Lob.new()
	thrown.launch(self, thrower, definition, from, to)
	add_child(thrown)
	thrown.global_position = from
	lobbed.emit(thrown)


## Lights the fuse of what somebody carries who has just fallen.
func light(carrier: Combatant, definition: FuseDefinition) -> void:
	var fuse := Fuse.new()
	fuse.light(self, carrier, definition)
	add_child(fuse)
	fuse.global_position = carrier.position
	fuse_lit.emit(fuse)


func detonate(by: Combatant, blast: BlastDefinition, at: Vector3) -> void:
	detonated.emit(by, blast, at)
	hits.strike(by, blast.hit, at, Vector3.FORWARD)
	if blast.own_hit:
		hits.strike_own(by, blast.own_hit, at)
	if blast.leftover:
		place_field(by, blast.leftover, at)


func rally(combatant: Combatant, amount: float) -> void:
	compass.push(combatant.emblem, amount, combatant.allegiance())
	rallied.emit(combatant)


func divide(who: Combatant, by: AbilityDefinition) -> void:
	divided.emit(who, by)


func give_sign(who: Combatant, title: StringName) -> void:
	sign_given.emit(who, title)


## Drops everything still in flight, for when the fighters are replaced.
func clear_leftovers() -> void:
	scheduler.clear()
	for child in get_children():
		if child is Projectile or child is LingeringField or child is Onslaught or child is Lob or child is Fuse or child is HuntingPack:
			child.queue_free()


func _on_status_ticked(status: StatusDefinition, source: Combatant, victim: Combatant) -> void:
	var amount := DamageRules.plain_amount(source, status.tick_damage)
	dealer.deal(source, victim, amount, HitReport.Kind.BURN)
