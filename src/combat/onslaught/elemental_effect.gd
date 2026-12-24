class_name ElementalEffect
extends Resource
## What an onslaught does besides hurting, when it carries a certain emblem. Subclass it for new kinds.


func begin(_onslaught: Onslaught) -> void:
	pass


## It has struck [param _victim].
func touch(_onslaught: Onslaught, _victim: Combatant) -> void:
	pass


## With every strike, whether it met anyone or not.
func sweep_over(_onslaught: Onslaught) -> void:
	pass
