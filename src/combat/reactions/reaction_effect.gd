class_name ReactionEffect
extends Resource
## One consequence of a reaction. Subclass it to invent new ones.


func execute(_context: ReactionContext) -> void:
	push_error("ReactionEffect.execute() must be overridden")
