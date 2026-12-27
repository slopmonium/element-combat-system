class_name Combatant
extends Node
## Everything the rules need to know about one fighter, whoever controls it.
## Its parent is the body that stands in the world.

## How high the chest is, as a share of the height.
const HEART := 0.65

signal hit_taken(report: HitReport)
signal poise_broken
signal launched(impulse: Vector3)
## Its attack met nobody, and it is helpless for this many seconds.
@warning_ignore("unused_signal")
signal overreached(seconds: float)
signal cooldowns_shortened(seconds: float)
signal defeated
## It is on another side of the wheel from now on.
signal emblem_changed

var display_name := ""
var emblem: Emblem.Id = Emblem.Id.NONE:
	set(value):
		if value != emblem:
			emblem = value
			emblem_changed.emit()
var faction: Faction.Id = Faction.Id.ENEMY
## Base damage that every multiplier applies to.
var power := 100.0
## How close to its centre an attack has to reach.
var radius := 0.45
## How tall its body is, in metres.
var height := 1.7
## How much larger it is than usual right now. Its radius and height already contain it.
var growth := 1.0
## How tall it still is while it lies on the ground, for whoever flies. 0 for whoever keeps standing.
var fallen_height := 0.0
## Cannot act. Its body keeps this up to date.
var helpless := false
## How much further than a living body the blow that fells it throws it. 0 drops where it stood.
var tumble := 0.0
## False while waiting on the bench.
var on_field := true
var invulnerable := false
## Only looks as if somebody were there. Whatever strikes it goes through.
var hollow := false
## Not looking for a fight, though one can be picked with it.
var calm := false
## So lost in something that the first blow throws it off balance.
var engrossed := false
## Lies there and sees nobody.
var asleep := false
## Fights those of its own side who hold the opposite emblem and feud as well.
var feuding := false
## Keeps poise damage from interrupting it.
var steadfast := false
## How much harder than usual the blows of some emblems shake its poise.
var shaken_by: Dictionary[Emblem.Id, float] = {}
## Set by a dodge or swap, spent by the next hit.
var opening_ready := false

var stats := StatBlock.new()
var marks := MarkSlot.new()
var energy := Energy.new()
var streak := HitStreak.new()
var statuses := StatusReceiver.new(stats)
var ward := Ward.new()
## What has to break before it can be hurt, or null.
var shell: OuterShell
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
		return position + Vector3.UP * stature() * HEART


func setup(maximum_health: float, maximum_poise: float) -> void:
	health = Health.new(maximum_health)
	poise = Poise.new(maximum_poise)
	health.emptied.connect(_on_health_emptied)


## How tall it is right now.
func stature() -> float:
	return fallen_height if helpless and fallen_height > 0.0 else height


func is_alive() -> bool:
	return health != null and not health.is_empty()


## Whose side it is currently fighting on, which taming changes.
func allegiance() -> Faction.Id:
	if statuses.suffers(StatusDefinition.Affliction.TAMED):
		return Faction.other(faction)
	return faction


func is_hostile_to(other: Combatant) -> bool:
	return other != self and (is_rival_of(other) or other.faction != allegiance() or other.allegiance() != allegiance())


## Whether the two are on the same side and fight each other all the same.
func is_rival_of(other: Combatant) -> bool:
	return feuding and other.feuding and other.faction == faction and Emblem.distance(emblem, other.emblem) == Emblem.OPPOSITE_DISTANCE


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
