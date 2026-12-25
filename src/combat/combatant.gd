class_name Combatant
extends Node
## Everything the rules need to know about one fighter, whoever controls it.
## Its parent is the body that stands in the world.

## How high the chest is, as a share of the height.
const HEART := 0.65

signal hit_taken(report: HitReport)
signal poise_broken
signal launched(impulse: Vector3)
signal cooldowns_shortened(seconds: float)
signal defeated

var display_name := ""
var emblem: Emblem.Id = Emblem.Id.NONE
var faction: Faction.Id = Faction.Id.ENEMY
## Base damage that every multiplier applies to.
var power := 100.0
## How close to its centre an attack has to reach.
var radius := 0.45
## How tall its body is, in metres.
var height := 1.7
## False while waiting on the bench.
var on_field := true
var invulnerable := false
## Not looking for a fight, though one can be picked with it.
var calm := false
## So lost in something that the first blow throws it off balance.
var engrossed := false
## Lies there and sees nobody.
var asleep := false
## Only looks like somebody. Any blow undoes it.
var hollow := false
## Keeps poise damage from interrupting it.
var steadfast := false
## Set by a dodge or swap, spent by the next hit.
var opening_ready := false

var stats := StatBlock.new()
var marks := MarkSlot.new()
var energy := Energy.new()
var streak := HitStreak.new()
var statuses := StatusReceiver.new(stats)
var shelter := Shelter.new()
var health: Health
var poise: Poise

var body: Node3D:
	get:
		return get_parent() as Node3D
var position: Vector3:
	get:
		return body.global_position
## The middle of its chest, where blows are seen and heard to land.
var heart: Vector3:
	get:
		return position + Vector3.UP * height * HEART


func setup(maximum_health: float, maximum_poise: float) -> void:
	health = Health.new(maximum_health)
	poise = Poise.new(maximum_poise)
	health.emptied.connect(_on_health_emptied)


func is_alive() -> bool:
	return health != null and not health.is_empty()


## Whose side it is currently fighting on, which taming changes.
func allegiance() -> Faction.Id:
	if statuses.suffers(StatusDefinition.Affliction.TAMED):
		return Faction.other(faction)
	return faction


func is_hostile_to(other: Combatant) -> bool:
	return other != self and (other.faction != allegiance() or other.allegiance() != allegiance())


func _physics_process(delta: float) -> void:
	if not is_alive():
		return
	health.advance(delta)
	poise.advance(delta)
	marks.advance(delta)
	streak.advance(delta)
	statuses.advance(delta)


func _on_health_emptied() -> void:
	statuses.clear()
	marks.clear()
	defeated.emit()
