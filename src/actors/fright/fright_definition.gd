class_name FrightDefinition
extends Resource
## How an enemy behaves that is only brave in company.

## A companion this near is company.
@export var company_range := 12.0
## Seconds that it holds out alone before it runs.
@export var holds_out := 0.5
## Seconds that it runs before it gives up.
@export var runs_for := 3.4
## Nobody nearer than this: it does not have to run.
@export var safe_distance := 11.0
## What it does when it cannot run any more. Its duration says for how long.
@export var giving_up: AbilityDefinition
