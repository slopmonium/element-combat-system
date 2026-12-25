class_name CampMember
extends Resource
## Someone who lives in a camp, and where they stand in it. They look at its middle.

@export var definition: EnemyDefinition
## From the middle of the camp: how far to the right, and how far out.
@export var offset := Vector2.ZERO
## Which wagon of a caravan they belong to. Their place is measured from it then: to its right,
## and toward its rear.
@export var wagon := 0
## How high above the ground, for whoever stands on something.
@export var up := 0.0
@export_group("Habits")
## Their chance to rally instead of attacking, if it is not the usual one of their kind.
@export_range(-1.0, 1.0) var rally_chance := -1.0
## What they do now and then while nobody comes.
@export var pastime: AbilityDefinition
## Seconds between two rounds of it, for those who do it all at once. 0 for whenever they like.
@export var pastime_beat := 0.0
## The shortest and longest pause between two rounds, for those without a beat.
@export var pastime_pause := Vector2(1.5, 5.0)
## How they sleep, if they do nothing else.
@export var sleep: SleepDefinition
## What they do all the time while nobody comes, instead of strolling about.
@export var habit: Habit
## Whether the others line up beside them, in a camp that fights in line.
@export var leads := false
## Whether they stay in their place and hold a thread to each of the others, see [Kinship].
@export var keeps_kin := false
## Whether they only look like somebody. The others in the camp hide among them, see [Masquerade].
@export var hollow := false
