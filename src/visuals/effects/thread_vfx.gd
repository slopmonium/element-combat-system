class_name ThreadVfx
extends Node
## Shows who is sheltered by somebody else from afar, by a thread between the two.

@export var battle: Battle

var _looks: Dictionary[Combatant, ThreadLook] = {}


func _ready() -> void:
	battle.combatant_joined.connect(func(combatant: Combatant) -> void:
		combatant.shelter.changed.connect(_on_changed.bind(combatant)))
	battle.combatant_left.connect(func(combatant: Combatant) -> void: _looks.erase(combatant))
	battle.dealer.dealt.connect(func(report: HitReport) -> void:
		if report.sheltered and report.victim.shelter.holder and _looks.has(report.victim):
			_looks[report.victim].light_up())


func _on_changed(is_up: bool, combatant: Combatant) -> void:
	if combatant.shelter.holder == null:
		return
	if not is_up:
		if _looks.has(combatant):
			_looks[combatant].tear()
		return
	if not _looks.has(combatant):
		var to := combatant.body as Actor
		_looks[combatant] = ThreadLook.new(combatant.shelter.holder.body as Actor, to, EmblemCatalog.color_of(combatant.emblem))
		to.add_child(_looks[combatant])
	_looks[combatant].spin()
