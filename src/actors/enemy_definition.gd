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
@export_group("Behaviour")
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
@export_group("Territory")
## How near anyone may come before it minds. Without a limit it is always looking for a fight.
@export var notice_range := INF
## How far from its home it follows them.
@export var leash := INF
## How far it strolls while nobody comes.
@export var roam_radius := 0.0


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
