class_name CampDefinition
extends Resource
## A camp in one of the lands: where it lies, what it looks like, and who lives there.

enum Look { TENTS, BARRICADE, ASSEMBLY }

## How far to the right of the land's middle, looking out from the court, and how far out.
@export var at := Vector2.ZERO
## The radius of the ground they have trodden bare.
@export var wide := 8.0
@export var look := Look.TENTS
@export var members: Array[CampMember] = []
@export_group("Territory")
## How near anyone may come before they mind, how far they follow, and how far they stroll.
@export var notice := 13.0
@export var leash := 30.0
@export var roam := 2.5
