class_name Kinship
extends RefCounted
## One in the middle who holds a [KinThread] to each of the others.

var _keeper: Actor


func enlist(actor: Actor, keeps: bool, battle: Battle) -> void:
	if not keeps:
		actor.add_child(KinThread.new(self, actor, battle))
		return
	_keeper = actor
	actor.tree_exiting.connect(func() -> void: _keeper = null)


## Null while nobody is there.
func keeper() -> Actor:
	return _keeper
