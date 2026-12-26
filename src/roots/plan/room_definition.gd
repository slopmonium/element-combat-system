class_name RoomDefinition
extends Resource
## One room of the Roots: how it is drawn, who lives there, and what opens its way out.

## What has to be done. If nothing is, the way out stands open.
enum Task { FOES = 1, LAMPS = 2, STONES = 4 }

@export var title := ""
## See [RoomFittings] for the letters.
@export_multiline var drawing := ""
@export_flags("Foes", "Lamps", "Stones") var tasks := 0
## The digits of the drawing stand for these, beginning at 1.
@export var foes: Array[RoomFoe] = []
## What the glyph stones show, in the order of the drawing.
@export var glyphs: Array[Emblem.Id] = []
## In which order they want to be struck.
@export var order: Array[Emblem.Id] = []
## Who comes when a wrong stone is struck.
@export var beast: RoomFoe
## What can be read there.
@export_multiline var words := ""


func plan() -> RoomPlan:
	return RoomPlan.new(drawing)
