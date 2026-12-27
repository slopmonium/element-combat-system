class_name Actor
extends CharacterBody3D
## A fighter in the world. Coordinates its components and decides what it may do now.
## It does not know who controls it or what it looks like.

## Everything is set up and it has joined the battle.
signal prepared
signal staggered
signal recovered
signal jumped
## It pulls itself up onto something, which takes this many seconds.
signal climbed(seconds: float)
## A foot came down. Raised by whatever animates it.
@warning_ignore("unused_signal")
signal stepped
signal fell
## It turned into loose pages, or came out of them, which hides where it went.
@warning_ignore("unused_signal")
signal scattered
## It goes on as somebody else, see [method become].
signal transformed

const JUMP_SPEED := 10.0
const WORLD_LAYER := Ground.SOLID
const ACTOR_LAYER := 2
## How high above its feet it can take hold, as a share of its height.
const GRASP := 1.25
## What it steps over while walking, and what it has to climb, in metres.
const STEP := 0.55
const SMALLEST_STEP := 0.08
## It only takes hold once it hardly rises any more.
const SLOW_RISE := 4.5
## Whoever runs into a wall more slantingly than this only slides along it.
const HEAD_ON := -0.6

var definition: ActorDefinition
var cooldowns := Cooldowns.new()
## Runs for its life, which shows in how it runs.
var panicking := false
## Cannot be hurt, whatever it is doing. For scripted moments.
var protected := false

var _battle: Battle
var _stagger_left := 0.0
var _growing: Tween

@onready var combatant: Combatant = $Combatant
@onready var motor: ActorMotor = $Motor
@onready var abilities: AbilityRunner = $Abilities
@onready var _shape: CollisionShape3D = $Shape


## Call once it is in the tree.
func setup(battle: Battle, actor_definition: ActorDefinition, faction: Faction.Id, emblem: Emblem.Id) -> void:
	_battle = battle
	_embody(actor_definition)
	combatant.emblem = emblem
	combatant.faction = faction
	combatant.hollow = definition.hollow
	combatant.setup(definition.max_health, definition.max_poise)
	combatant.poise_broken.connect(stagger)
	combatant.overreached.connect(stagger)
	combatant.launched.connect(motor.push)
	combatant.cooldowns_shortened.connect(cooldowns.advance)
	combatant.defeated.connect(_on_defeated)
	battle.join(combatant)
	prepared.emit()


## Goes on as somebody else, on the spot and as hurt as it is.
func become(another: ActorDefinition) -> void:
	_embody(another)
	combatant.poise = Poise.new(another.max_poise)
	if another.emblem != Emblem.Id.NONE:
		combatant.emblem = another.emblem
	transformed.emit()


## What its body is like.
func _embody(as_defined: ActorDefinition) -> void:
	definition = as_defined
	var capsule := CapsuleShape3D.new()
	capsule.radius = definition.radius
	capsule.height = definition.height
	_shape.shape = capsule
	_shape.position.y = definition.height / 2.0
	motor.turn_speed = definition.turn_speed
	combatant.display_name = definition.display_name
	combatant.power = definition.power
	combatant.radius = definition.radius
	combatant.height = definition.height
	combatant.fallen_height = definition.fallen_height
	combatant.tumble = definition.tumble


func _physics_process(delta: float) -> void:
	if combatant.health == null:
		return
	cooldowns.advance(delta * combatant.stats.value(Stat.Id.COOLDOWN_RATE))
	if not combatant.on_field:
		return
	_advance_stagger(delta)
	combatant.helpless = is_helpless()
	if combatant.helpless:
		abilities.interrupt()
	abilities.advance(delta * combatant.stats.value(Stat.Id.ATTACK_SPEED))
	_apply_ability_state()
	motor.advance(delta)
	_mind_walls()


## Staggered, stunned or defeated.
func is_helpless() -> bool:
	return (
		not combatant.is_alive()
		or _stagger_left > 0.0
		or combatant.statuses.suffers(StatusDefinition.Affliction.STUNNED)
	)


func can_use(ability: AbilityDefinition) -> bool:
	return (
		not is_helpless()
		and not motor.is_hauling()
		and abilities.can_cancel()
		and cooldowns.is_ready(ability)
		and combatant.energy.can_afford(ability.energy_cost)
	)


## Starts an ability, paying its cost. Check [method can_use] first.
func use(ability: AbilityDefinition, aim: Vector3, target: Combatant = null) -> void:
	var performance := AbilityUse.new()
	performance.ability = ability
	performance.user = combatant
	performance.battle = _battle
	performance.aim = (aim * Vector3(1, 0, 1)).normalized()
	performance.target = target
	cooldowns.start(ability)
	combatant.energy.drain(ability.energy_cost)
	if motor.is_nimble():
		motor.face_now(performance.aim)
	else:
		motor.face(performance.aim)
		performance.aim = -global_basis.z
	motor.slam_down()
	abilities.start(performance)


## Walks in [param direction], at up to [param pace] times its normal speed.
func walk(direction: Vector3, pace := 1.0) -> void:
	if is_helpless() or not abilities.can_cancel():
		motor.walk = Vector3.ZERO
		return
	if abilities.is_busy() and not direction.is_zero_approx():
		abilities.interrupt()
	motor.walk = direction * definition.move_speed * pace * combatant.stats.value(Stat.Id.MOVE_SPEED)
	motor.face(direction)


func jump() -> void:
	if is_helpless() or motor.is_hauling() or not motor.is_grounded() or not abilities.can_cancel():
		return
	abilities.interrupt()
	motor.jump(JUMP_SPEED)
	jumped.emit()


## Steps or climbs onto what is ahead in [param direction], if it can reach the top.
func climb(direction: Vector3) -> void:
	if is_helpless() or motor.is_hauling() or not abilities.can_cancel() or motor.rise() > SLOW_RISE:
		return
	var walking := motor.is_grounded()
	if walking and not is_on_wall():
		return
	var highest := STEP if walking else definition.height * GRASP
	var foothold := LedgeFinder.find(self, direction, _shape.shape as CapsuleShape3D, SMALLEST_STEP if walking else STEP * 0.5, highest)
	if foothold == LedgeFinder.NONE:
		return
	var height := foothold.y - global_position.y
	if walking:
		motor.haul(foothold, 0.08 + height * 0.12, Ground.moving_under(self, foothold))
		return
	abilities.interrupt()
	motor.face(direction)
	var seconds := 0.26 + height * 0.14
	motor.haul(foothold, seconds, Ground.moving_under(self, foothold))
	climbed.emit(seconds)


## Becomes this many times as large as usual, over [param seconds].
func grow(factor: float, seconds: float) -> void:
	if _growing:
		_growing.kill()
	_growing = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_growing.tween_method(_be_as_large_as, combatant.growth, factor, seconds).set_trans(Tween.TRANS_SINE)


func _be_as_large_as(factor: float) -> void:
	combatant.growth = factor
	combatant.radius = definition.radius * factor
	combatant.height = definition.height * factor
	var capsule := _shape.shape as CapsuleShape3D
	capsule.radius = combatant.radius
	capsule.height = combatant.height
	_shape.position.y = combatant.height / 2.0


func stagger(duration := -1.0) -> void:
	if not combatant.is_alive():
		return
	_stagger_left = duration if duration >= 0.0 else definition.stagger_duration
	abilities.interrupt()
	motor.walk = Vector3.ZERO
	staggered.emit()


## Is itself again at once, instead of reeling on.
func recover() -> void:
	if _stagger_left > 0.0:
		_stagger_left = 0.0
		recovered.emit()


## Steps onto or off the field, for party members.
func set_on_field(value: bool) -> void:
	combatant.on_field = value
	visible = value
	_shape.set_deferred(&"disabled", not value)
	if not value:
		abilities.interrupt()
		_stagger_left = 0.0
		motor.stop()


func _advance_stagger(delta: float) -> void:
	if _stagger_left <= 0.0:
		return
	_stagger_left -= delta
	motor.walk = Vector3.ZERO
	if _stagger_left <= 0.0:
		recovered.emit()


func _apply_ability_state() -> void:
	combatant.invulnerable = protected or abilities.is_invulnerable()
	combatant.steadfast = abilities.is_busy() and abilities.current.ability.steadfast
	_update_collision()
	if not abilities.is_busy():
		motor.lunge = Vector3.ZERO
		return
	var performance := abilities.current
	if not abilities.can_cancel():
		motor.walk = Vector3.ZERO
	if performance.has_target() and abilities.elapsed < performance.ability.track_until:
		var toward := (performance.target.position - global_position) * Vector3(1, 0, 1)
		if not toward.is_zero_approx():
			motor.face(toward)
			performance.aim = toward.normalized() if motor.is_nimble() else -global_basis.z
	motor.lunge = _lunge_velocity(performance)


## The living bump into each other, except while dodging or barging. Everyone stops at walls.
func _update_collision() -> void:
	var barging := abilities.is_lunging() and abilities.current.ability.barges
	var solid := combatant.is_alive() and not combatant.invulnerable and not barging
	collision_mask = WORLD_LAYER | ACTOR_LAYER if solid else WORLD_LAYER
	collision_layer = ACTOR_LAYER if combatant.is_alive() else 0


func _mind_walls() -> void:
	if abilities.is_lunging() and abilities.current.ability.crash_stagger > 0.0 and is_on_wall() and get_wall_normal().dot(abilities.current.aim) < HEAD_ON:
		stagger(abilities.current.ability.crash_stagger)


func _lunge_velocity(performance: AbilityUse) -> Vector3:
	var ability := performance.ability
	if not abilities.is_lunging():
		return Vector3.ZERO
	if ability.lunge_stops_at_target and performance.has_target():
		var gap := CombatantRegistry.flat_distance(global_position, performance.target.position)
		if gap <= combatant.radius + performance.target.radius + ability.lunge_gap:
			return Vector3.ZERO
	var speed := ability.lunge_distance / (ability.lunge_end - ability.lunge_start)
	return performance.aim * speed * combatant.stats.value(Stat.Id.ATTACK_SPEED)


func _on_defeated() -> void:
	abilities.interrupt()
	motor.walk = Vector3.ZERO
	fell.emit()
