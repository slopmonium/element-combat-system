class_name CampDefinition
extends Resource
## A camp in one of the lands: where it lies, what it looks like, and who lives there.

enum Look { TENTS, BARRICADE, ASSEMBLY, GATE, YARD, READING, COPYISTS, HUTS, FENCE, CARAVAN, NONE }

## How far to the right of the land's middle, looking out from the court, and how far out.
@export var at := Vector2.ZERO
## The radius of the ground they have trodden bare.
@export var wide := 8.0
## NONE if a landmark stands there already.
@export var look := Look.TENTS
## Whether they live beside the emblems' quarrel: their land is free without them, and nobody calls
## them for help.
@export var is_apart := false
@export var members: Array[CampMember] = []
## Which way they all look, across and out. ZERO if they look at the middle of the camp.
@export var outlook := Vector2.ZERO
## Whether they fight side by side, see [Formation].
@export var in_line := false
@export_group("Territory")
## What flies at whoever strikes a hollow one, if some of them are, see [Masquerade].
@export var leavings: ProjectileDefinition
## Whether they never look up, and only mind whoever they hear.
@export var by_ear := false
## How near anyone may come before they mind, how far they follow, and how far they stroll.
@export var notice := 13.0
@export var leash := 30.0
@export var roam := 2.5
## Whether they never stay in one place, see [Caravan].
@export var travels := false
## How far out nobody may come unasked. Whoever stays on the court's side of it is left alone.
@export var border := INF
## Whether they never cross that border either, and how they duck behind it.
@export var keeps_behind := false
@export var duck: AbilityDefinition
