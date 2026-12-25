class_name ShelterVfx
extends Node
## Shows who shelters whom. It only listens.

@export var battle: Battle


func _ready() -> void:
	battle.combatant_joined.connect(_on_joined)


func _on_joined(combatant: Combatant) -> void:
	var shelter := Shelter.of(combatant.body)
	if shelter == null:
		return
	var shown: Array[ShelterLook] = [] # at most one
	shelter.raised.connect(func() -> void:
		shown.append(ShelterLook.new(combatant, shelter.definition.reach))
		combatant.body.add_child(shown[0]))
	shelter.lowered.connect(func() -> void: shown.pop_back().fade_away())
	shelter.covered.connect(func(companion: Combatant) -> void: shown[0].cover(companion))
	shelter.uncovered.connect(func(companion: Combatant) -> void:
		if not shown.is_empty():
			shown[0].uncover(companion))
