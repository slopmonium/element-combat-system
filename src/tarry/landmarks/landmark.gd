class_name Landmark
extends Node3D
## One of the sights of Tarry. It is built where its node stands in the scene, and named
## after that node.


func _ready() -> void:
	add_child(Structure.fixed("tarry_" + String(name).to_snake_case(), _raise, TarryMaterial.built()))
	_furnish()


## Builds what is seen and solid.
func _raise(_m: Masonry) -> void:
	pass


## Adds what is more than stone and wood.
func _furnish() -> void:
	pass


func _write(words: String, at: Vector3, reach := 3.0) -> void:
	var inscription := Inscription.new(words, reach)
	inscription.position = at
	add_child(inscription)
