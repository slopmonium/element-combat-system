class_name LightSwell
extends Node3D
## Domes of light that swell from one spot, one after the other, as if it breathed out. They
## keep their speed and lose their strength.

const DOMES := 3
const BETWEEN := 0.2
const LASTING := 0.8
## How high they are against how wide.
const FLATNESS := 0.55

var _domes: Array[ShowPiece] = []
var _color: Color


func _init(color: Color) -> void:
	_color = color
	var shell := SphereMesh.new()
	shell.radius = 1.0
	shell.height = 2.0
	shell.radial_segments = 48
	shell.rings = 24
	for index in DOMES:
		var dome := ShowPiece.new(shell, FieldLook.DOME)
		dome.visible = false
		_domes.append(dome)
		add_child(dome)


static func materials() -> Array[Material]:
	return EffectSamples.of_shaders([FieldLook.DOME])


## [param since] is how many seconds ago the first began to swell. Below 0 there is none.
func show_moment(middle: Vector3, reach: float, since: float) -> void:
	for index in _domes.size():
		var share := ShowPiece.share(since, index * BETWEEN, index * BETWEEN + LASTING)
		var dome := _domes[index]
		dome.visible = share > 0.0 and share < 1.0
		if not dome.visible:
			continue
		var wide := reach * lerpf(0.22, 1.35, 1.0 - pow(1.0 - share, 1.8)) * pow(0.88, index)
		dome.global_transform = Transform3D(Basis.from_scale(Vector3(wide, wide * FLATNESS, wide)), middle)
		dome.with(&"color", Color(_color, smoothstep(0.0, 0.25, share) * (1.0 - share * share) * pow(0.75, index))).with(&"pulse", 1.0 - share)
