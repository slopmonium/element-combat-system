class_name BlastDefinition
extends Resource
## Something that goes off at a place and strikes all around it.

enum Style {
	FIRE, ## A jug of burning oil.
	CRYSTAL, ## A splinter that more of them grow from.
}

@export var style := Style.FIRE
## What foes of whoever caused it get.
@export var hit: HitDefinition
## What their own side gets. Without it they are spared.
@export var own_hit: HitDefinition
## What goes on burning there, or null.
@export var leftover: LingeringFieldDefinition


## How far from the middle one is safe, in metres.
func reach() -> float:
	return maxf(hit.reach, own_hit.reach if own_hit else 0.0)
