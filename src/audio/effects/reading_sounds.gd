class_name ReadingSounds
extends Node
## A page turns when somebody finds something to read.

@export var attention: Attention
@export var plain: PlainSounds
@export var page: SoundCue


func _ready() -> void:
	attention.reading.connect(func(words: String) -> void:
		if words:
			plain.play(page))
