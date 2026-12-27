class_name Moult
extends Node
## Lets an enemy come out of its [OuterShell] once that is broken. It goes on in the same body, as whoever
## was inside. Nothing can keep it from that: if it is stopped on the way, it is out at once.

## The sign it gives when it is out.
const OUT := &"out_of_shell"

@export var actor: Actor

var _battle: Battle
var _definition: ShellDefinition
var _is_out := false


func _ready() -> void:
	set_physics_process(false)


func setup(battle: Battle, definition: ShellDefinition) -> void:
	if definition == null:
		return
	_battle = battle
	_definition = definition
	var shell := OuterShell.new(definition.toughness, actor.combatant.emblem)
	shell.broken.connect(set_physics_process.bind(true))
	actor.combatant.shell = shell
	actor.abilities.interrupted.connect(func(ability: AbilityDefinition) -> void:
		if ability == definition.breaking_out and not _is_out and actor.combatant.is_alive():
			battle.give_sign(actor.combatant, OUT))
	battle.sign_given.connect(func(who: Combatant, title: StringName) -> void:
		if who == actor.combatant and title == OUT:
			_come_out())


## Not in the middle of the blow that broke it, which has more to do.
func _physics_process(_delta: float) -> void:
	set_physics_process(false)
	if not actor.combatant.is_alive():
		return
	actor.combatant.statuses.clear()
	actor.recover()
	actor.combatant.steadfast = true
	actor.use(_definition.breaking_out, -actor.global_basis.z)


func _come_out() -> void:
	if _is_out:
		return
	_is_out = true
	actor.combatant.shell = null
	actor.become(_definition.inside)
	EnemyBrain.of(actor).take_on(_definition.inside)
