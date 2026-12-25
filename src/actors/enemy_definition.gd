class_name EnemyDefinition
extends ActorDefinition
## An enemy archetype. Any emblem can be given to it when it is spawned.

@export var attacks: Array[EnemyAttack] = []
@export var rally: AbilityDefinition
@export_group("Behaviour")
## Distance it tries to keep while waiting for its turn.
@export var preferred_distance := 4.0
## How fast it walks meanwhile, as a share of its speed.
@export var waiting_pace := 0.45
@export var rest_minimum := 1.0
@export var rest_maximum := 2.2
## Chance to rally instead of attacking, when its emblem does not rule.
@export_range(0.0, 1.0) var rally_chance := 0.2
## What it does now and then while nobody comes.
@export var pastime: AbilityDefinition
## How it ducks behind its border while somebody strikes it from beyond, see [Cover].
@export var duck: AbilityDefinition
## Seconds between two rounds of it, for those who do it all at once. 0 for whenever they like.
@export var pastime_beat := 0.0
## The shortest and longest pause between two rounds, for whoever keeps no beat.
@export var pastime_pause := Vector2(1.5, 5.0)
## How it sleeps while nobody disturbs it. Null for whoever is always awake.
@export var sleep: SleepDefinition
@export_group("Territory")
## How near anyone may come before it minds. Without a limit it is always looking for a fight.
@export var notice_range := INF
## Whether it never looks up, and only minds whoever it hears from there. See [Loudness].
@export var by_ear := false
## How far from its home it follows them.
@export var leash := INF
## How far it strolls while nobody comes.
@export var roam_radius := 0.0
## Whether it fights from where it lives, and never leaves the spot.
@export var stays := false
@export_group("Nature")
## Only looks like somebody, see [Masquerade].
@export var hollow := false
