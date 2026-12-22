class_name QuietParts
extends Node
## Parts of the interface that only a fight needs. In a place where ideologies matter they
## always show. Elsewhere they come and go with the fight.

const FADE_SPEED := 2.5

@export var watch: FightWatch
@export var parts: Array[Control] = []

var always := true

var _shown := 1.0


func _ready() -> void:
	_show(1.0 if always else 0.0)


func _process(delta: float) -> void:
	var wanted := 1.0 if always or watch.is_fighting else 0.0
	if _shown != wanted:
		_show(move_toward(_shown, wanted, delta * FADE_SPEED))


func _show(share: float) -> void:
	_shown = share
	for part in parts:
		part.modulate.a = share
		part.visible = share > 0.0
