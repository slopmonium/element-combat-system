class_name GateWorks
extends RefCounted
## Which gates of a room stand open. Each lever has two sets of gates that trade places: when it is
## pulled the open ones shut, and the shut ones open.

signal changed

## Lever: the gates that stand open at first, and those that are shut.
const SETS: Dictionary[String, String] = { "L": "GH", "M": "JK" }
const GATES := "GHJK"

var _pulled: Dictionary[String, bool] = {}


func pull(lever: String) -> void:
	_pulled[lever] = not _pulled.get(lever, false)
	changed.emit()


func is_open(gate: String) -> bool:
	for lever in SETS:
		if gate in SETS[lever]:
			return (SETS[lever].find(gate) == 0) != _pulled.get(lever, false)
	return true
