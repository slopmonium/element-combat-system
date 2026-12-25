class_name Breakable
extends Strikable
## Something that gives way after enough blows. What throws a fighter off balance breaks it
## sooner.

signal broke

## How much poise damage it bears.
@export var toughness := 100.0


func _init(made_of := Stuff.WOOD, wide := 1.0, bears := 100.0) -> void:
	super(made_of, wide)
	toughness = bears


func take(hit: HitDefinition) -> void:
	super(hit)
	toughness -= hit.poise_damage
	if toughness <= 0.0 and available:
		available = false
		broke.emit()
