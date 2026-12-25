class_name Breakable
extends Strikable
## Something that gives way after enough blows. What throws a fighter off balance breaks it
## sooner.

signal broke

## How much poise damage it bears.
@export var toughness := 100.0

var _borne := 0.0


func _init(made_of := Stuff.WOOD, wide := 1.0, bears := 100.0) -> void:
	super(made_of, wide)
	toughness = bears


func take(hit: HitDefinition) -> void:
	super(hit)
	_borne += hit.poise_damage
	if _borne >= toughness and available:
		available = false
		broke.emit()


## Somebody mended it.
func restore() -> void:
	_borne = 0.0
	available = true
