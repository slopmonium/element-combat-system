class_name FuseLook
extends Node3D
## Shows that somebody who has fallen is about to blow up: they flash faster and faster, and a
## flame on them grows.

## Seconds between flashes at first and in the end.
const SLOW := 0.24
const QUICK := 0.07
const FLAME := Vector2(0.7, 1.7)
## How far above the ground the flame stands.
const LIFT := 0.32

var _visual: ActorVisual
var _burning: float
var _color: Color
var _flame := FurnaceFlame.new()
var _age := 0.0
var _until_flash := 0.0


func _init(visual: ActorVisual, burning: float, color: Color) -> void:
	_visual = visual
	_burning = burning
	_color = color
	add_child(_flame)


func _process(delta: float) -> void:
	_age += delta
	_until_flash -= delta
	var share := minf(_age / _burning, 1.0)
	_flame.follow(global_position + Vector3.UP * LIFT, delta, lerpf(FLAME.x, FLAME.y, share), _color.lightened(0.25 * share))
	if _until_flash > 0.0:
		return
	_until_flash = lerpf(SLOW, QUICK, share)
	_visual.flash(Color(_color.lightened(0.6), 0.9), _until_flash * 0.5)
