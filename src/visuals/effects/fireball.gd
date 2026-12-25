class_name Fireball
extends Node3D
## Fire that bursts out of one place, as wide as what it strikes, and is gone at once.

const GROWING := 0.13
const LASTING := 0.5
## Each layer: how wide it is above, how wide below and how high, against its reach.
const LAYERS: Array[Vector3] = [Vector3(1.0, 0.55, 0.42), Vector3(0.62, 0.42, 0.85), Vector3(0.28, 0.30, 1.15)]
const RAGGED := 0.55

var _layers: Array[Fumes] = []
var _age := 0.0


func _init(at: Vector3, reach: float, color: Color) -> void:
	position = at
	for index in LAYERS.size():
		var layer := LAYERS[index]
		var fumes := Fumes.new(Vector2(layer.y, layer.x), color.lightened(0.14 * index), randf(), RAGGED)
		fumes.basis = Basis(Vector3.RIGHT, PI / 2.0).scaled_local(Vector3(reach, reach, layer.z * reach))
		_layers.append(fumes)
		add_child(fumes)
	_show()


func _process(delta: float) -> void:
	_age += delta
	if _age >= LASTING:
		queue_free()
		return
	_show()


func _show() -> void:
	var grown := ease(minf(_age / GROWING, 1.0), 0.4)
	for fumes in _layers:
		fumes.show_moment(grown, 1.0 - smoothstep(GROWING, LASTING, _age))
