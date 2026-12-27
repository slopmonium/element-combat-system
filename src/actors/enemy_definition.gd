class_name EnemyDefinition
extends ActorDefinition
## An enemy archetype. One without an emblem of its own can be given any when it is spawned.

@export var attacks: Array[EnemyAttack] = []
@export var rally: AbilityDefinition
## How many of them come at once.
@export_range(1, 8) var pack := 1
## Others who come along with it.
@export var companions: Array[EnemyDefinition] = []
## What all of them are called together, if that is not its own name.
@export var company := ""
## What goes off after it has fallen, or null.
@export var keg: FuseDefinition
## How it protects the others of its side, or null.
@export var shelter: ShelterDefinition
## How it hides among false copies of itself, or null.
@export var doubles: DoublesDefinition
## What it does as one of several who fight over a crown, or null.
@export var claim: ClaimDefinition
## What has to break before anybody can hurt it, and who comes out then, or null.
@export var shell: ShellDefinition
@export_group("Behaviour")
## What it does in a fight instead of choosing among its attacks, or null.
@export var fights_by: Habit
## For those who are only brave in company. Null never loses its courage.
@export var fright: FrightDefinition
## What it does without waiting for its turn. The first ones go first.
@export var reflexes: Array[Reflex] = []
## How much faster it comes back for more when its foe is all but defeated, as a share. The less the
## foe is hurt, the less so.
@export var bloodthirst := 0.0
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
## What it does there all the time while nobody comes, or null.
@export var habit: Habit
## Whether it fights from where it lives, and never leaves the spot.
@export var stays := false
@export_group("Nature")
## Is made of paper and loses a page now and then, as the hollow ones of a [Masquerade] do.
@export var of_paper := false


## Everything it can do, each once.
func abilities() -> Array[AbilityDefinition]:
	var known: Dictionary[AbilityDefinition, bool] = {}
	for attack in attacks:
		known[attack.ability] = true
	for reflex in reflexes:
		known[reflex.ability] = true
	if rally:
		known[rally] = true
	if fright:
		known[fright.giving_up] = true
	if claim:
		for ability in claim.abilities():
			known[ability] = true
	if fights_by:
		for ability in fights_by.abilities():
			known[ability] = true
	if shell:
		for ability in shell.abilities():
			known[ability] = true
	return known.keys()


## How many come at once.
func numbers() -> int:
	return pack + companions.size()


## What it is called when it is called up, with everybody who comes along.
func called() -> String:
	return company if company else display_name


## The emblem it wears if [param wanted] is asked for.
func emblem_for(wanted: Emblem.Id) -> Emblem.Id:
	return wanted if emblem == Emblem.Id.NONE else emblem
