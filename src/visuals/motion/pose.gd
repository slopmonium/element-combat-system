class_name Pose
extends RefCounted
## One moment of a body's movement. Each kind of body has its own way to describe it.


## On the way to another pose of the same kind, from 0 to 1.
func blended(to: Pose, weight: float) -> Pose:
	return to if weight > 0.5 else self


## Forgets whole turns, so that a finished spin does not unwind.
func unwound() -> Pose:
	return self
