class_name ShelterDefinition
extends Resource
## How an enemy protects the others of its side who stand near it.

## What it gives to each of them for as long as they stay.
@export var status: StatusDefinition
## Metres around it.
@export var reach := 9.0
## Nobody is sheltered while the one who shelters has this status, or null.
@export var broken_by: StatusDefinition
