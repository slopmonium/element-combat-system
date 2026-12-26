class_name FlameLife
extends RefCounted
## How long a flame lasts that somebody carries. Running and draughts eat it up, and it rests in a niche.

const SECONDS := 9.0
## How much faster it burns while its bearer runs, and in a draught.
const RUNNING := 1.8
const DRAUGHT := 3.5
## How much of it comes back in each second in a niche.
const RECOVERY := 0.6

var left := 0.0


func light() -> void:
	left = 1.0


func is_burning() -> bool:
	return left > 0.0


func advance(delta: float, runs: bool, in_draught: bool, in_niche: bool) -> void:
	if not is_burning():
		return
	if in_niche:
		left = minf(left + RECOVERY * delta, 1.0)
		return
	left = maxf(left - delta / SECONDS * (RUNNING if runs else 1.0) * (DRAUGHT if in_draught else 1.0), 0.0)
