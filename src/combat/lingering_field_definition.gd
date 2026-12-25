class_name LingeringFieldDefinition
extends Resource
## An area that keeps working after its creator leaves the field.

enum Style { BANNER, DOME, PAGES, TRAIL, FIRE }

@export var style: Style = Style.BANNER
@export var duration := 10.0
@export var interval := 1.0
## Struck around the field every interval. Use a 360 degree arc.
@export var hit: HitDefinition
## Share of maximum health restored to the fielded ally each interval, if inside.
@export var heal := 0.0
## Moves with whichever ally is on the field.
@export var follows_ally := false
