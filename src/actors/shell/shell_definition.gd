class_name ShellDefinition
extends Resource
## What an enemy carries around itself, and who comes out of it.

## How much it takes before it breaks. The health of whoever is inside comes on top of that.
@export var toughness := 1500.0
## Whoever it is from then on. It keeps the health of the one it was, and has no looks of its own:
## the figure shows it without its shell.
@export var inside: EnemyDefinition
## How it gets out. A [SignCue] with the title [constant Moult.OUT] says when.
@export var breaking_out: AbilityDefinition
## Whether it holds its shell in front of itself and stops blows from there, as with a door.
@export var guards_front := false


## Everything that one can do because of it.
func abilities() -> Array[AbilityDefinition]:
	var result: Array[AbilityDefinition] = [breaking_out]
	result.append_array(inside.abilities())
	return result
