class_name ShelterVfx
extends Node
## Shows who is sheltered from the front, and which blows a [Shelter] keeps off. [ThreadVfx] shows
## those that somebody else holds up.

## An ordinary fighter's height, in metres.
const ORDINARY := 1.75

@export var battle: Battle

var _looks: Dictionary[Combatant, ShelterLook] = {}


func _ready() -> void:
	battle.combatant_joined.connect(func(combatant: Combatant) -> void:
		combatant.shelter.changed.connect(_on_changed.bind(combatant)))
	battle.combatant_left.connect(func(combatant: Combatant) -> void: _looks.erase(combatant))
	battle.dealer.dealt.connect(func(report: HitReport) -> void:
		if report.sheltered and _looks.has(report.victim):
			_looks[report.victim].light_up())


## Most fighters never have one, so it is made when it is needed first.
func _on_changed(is_up: bool, combatant: Combatant) -> void:
	var actor := combatant.body as Actor
	if not is_up or combatant.shelter.holder or _looks.has(combatant) or actor == null:
		return
	var look := ShelterLook.new(combatant.shelter, EmblemCatalog.color_of(combatant.emblem), actor.definition.height / ORDINARY)
	_looks[combatant] = look
	actor.add_child(look)
	look.appear()
