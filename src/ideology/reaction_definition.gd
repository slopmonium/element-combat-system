class_name ReactionDefinition
extends Resource
## What two colliding ideologies are called. Order of the pair does not matter.

enum Family { NONE, ACCORD, TENSION, SCHISM }

@export var display_name: String = ""
@export_multiline var description: String = ""
@export var first: Emblem.Id = Emblem.Id.NONE
@export var second: Emblem.Id = Emblem.Id.NONE



## The description without what it does when foes cause it.
func effect_on_foes() -> String:
	return description.get_slice(" On you:", 0)


func family() -> Family:
	return family_of(first, second)


## The wheel distance is the family.
static func family_of(a: Emblem.Id, b: Emblem.Id) -> Family:
	return Emblem.distance(a, b) as Family


static func family_name(value: Family) -> String:
	return (Family.keys()[value] as String).capitalize()
