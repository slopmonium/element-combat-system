class_name LoadingStep
extends RefCounted
## One small piece of getting the game ready.

## What the player reads meanwhile.
var caption: String
var work: Callable
## Roughly how many milliseconds it takes, so that the bar moves evenly.
var cost: float
## Its real work happens when the next picture is drawn, so it needs one to itself.
var needs_picture: bool


func _init(what: String, how: Callable, milliseconds := 1.0, draws := false) -> void:
	caption = what
	work = how
	cost = milliseconds
	needs_picture = draws
