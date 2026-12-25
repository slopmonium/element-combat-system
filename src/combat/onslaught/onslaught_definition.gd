class_name OnslaughtDefinition
extends Resource
## A strike that goes on for a while and moves along with whoever makes it: a breath, a charge.

enum Kind { BREATH, TRAMPLE }

@export var kind: Kind = Kind.BREATH
@export var duration := 1.5
## Struck again and again, seen from the attacker.
@export var hit: HitDefinition
## Seconds between two strikes. At 0 it strikes all the time.
@export var interval := 0.2
## Nobody is struck twice.
@export var once_each := false
## Degrees that it turns through on its way, from the attacker's left to its right.
@export var sweep := 0.0
## What else it does, by the emblem of whoever makes it.
@export var elements: Dictionary[Emblem.Id, ElementalEffect] = {}


## Degrees from the aim to the left, at a share of the way.
func turn_at(share: float) -> float:
	return sweep * (0.5 - clampf(share, 0.0, 1.0))


## The full width of all that it covers, in degrees.
func width() -> float:
	return minf(hit.arc + sweep, 360.0)
