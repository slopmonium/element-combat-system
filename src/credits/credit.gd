class_name Credit
extends Resource
## Whose work the game uses, under which licence, and what was changed.

enum Kind { MUSIC, SOUND_EFFECTS, PICTURES, TOOLS }

@export var kind := Kind.SOUND_EFFECTS
@export var title: String = ""
@export var author: String = ""
@export var link: String = ""
@export var licence: String = ""
@export var licence_link: String = ""
## Empty when it is used as it came.
@export var changes: String = ""


static func kind_name(value: Kind) -> String:
	return (Kind.keys()[value] as String).capitalize()
