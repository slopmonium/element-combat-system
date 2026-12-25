class_name LandDefinition
extends Resource
## One of the six lands of the Commons: whose it is, how it looks, and who camps there.

const FOLDER := "res://data/commons"

@export var emblem: Emblem.Id = Emblem.Id.NONE
@export var title := ""
@export_group("Looks")
## What the colours of turf and grass are multiplied by.
@export var tint := Color.WHITE
@export var leaf_shade := Color(0.72, 0.30, 0.38)
@export var leaf_bright := Color(1.0, 0.68, 0.52)
@export_range(0.0, 1.0) var flowers := 0.12
## How much of the land has grass as high as the hip.
@export_range(0.0, 1.0) var tall_grass := 0.0
@export_group("Life")
## Where the sign floats that tells who holds the land: across, up and out.
@export var sign_at := Vector3(0, 14, 120)
@export var camps: Array[CampDefinition] = []


## Where nothing else may stand, such as around a landmark: how far across and out its middle
## is, and its radius.
@export var clearings: Array[Vector3] = []
## Where a grove has to stand, across and out. The others find their places around them.
@export var groves: Array[Vector2] = []
## Where nothing grows, such as under a floor. In the same measures.
@export var bare: Array[Vector3] = []

## Ways that somebody goes again and again.
@export var trails: Array[Trail] = []


## Whether a camp or a clearing is within [param room] of a place.
func is_kept_clear(at: Vector2, room: float) -> bool:
	var place := CommonsPlan.within(emblem, at)
	return (
		camps.any(func(camp: CampDefinition) -> bool: return place.distance_to(camp.at) < camp.wide + room)
		or clearings.any(func(clearing: Vector3) -> bool: return place.distance_to(Vector2(clearing.x, clearing.y)) < clearing.z + room)
		or trails.any(func(trail: Trail) -> bool: return trail.is_worn() and trail.distance_to(place) < trail.worn + minf(room, 1.2))
	)


## In the order of the wheel.
static func all() -> Array[LandDefinition]:
	var lands: Array[LandDefinition] = []
	lands.assign(ResourceFolder.load_all(FOLDER))
	lands.sort_custom(func(one: LandDefinition, other: LandDefinition) -> bool: return one.emblem < other.emblem)
	return lands
