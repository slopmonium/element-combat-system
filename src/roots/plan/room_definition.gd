class_name RoomDefinition
extends Resource
## One room of the Roots: how it is drawn, who lives there, and what opens its way out.

## What has to be done. If nothing is, the way out stands open.
enum Task { FOES = 1, LAMPS = 2, STONES = 4 }

@export var title := ""
## See [RoomFittings] for the letters.
@export_multiline var drawing := ""
## The tile along its wall that the way in, the way out and the door to the side are in front of. -1 is the middle.
@export var door_in := -1
@export var door_out := -1
@export var door_aside := -1
## How long the passage is that leads here, in metres.
@export var passage := 0.0
## How far the hidden side has broken through here: fire in the cracks of the Gaol, for instance.
@export_range(0.0, 1.0) var broken := 0.0
@export_flags("Foes", "Lamps", "Stones") var tasks := 0
## The digits of the drawing stand for these, beginning at 1.
@export var foes: Array[RoomFoe] = []
## What the glyph stones show, in the order of the drawing.
@export var glyphs: Array[Emblem.Id] = []
## In which order they want to be struck.
@export var order: Array[Emblem.Id] = []
## Whose stone each clue of the drawing tells of. How many claw marks it bears follows from the order,
## and one that has no place in it is struck out.
@export var clues: Array[Emblem.Id] = []
## What hidden ink says in a room without clues.
@export_multiline var ink := ""
## Who comes when a wrong stone is struck.
@export var beast: RoomFoe
## What can be read there.
@export_multiline var words := ""


func plan() -> RoomPlan:
	return RoomPlan.new(drawing)
