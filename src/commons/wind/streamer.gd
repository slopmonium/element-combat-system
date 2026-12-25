class_name Streamer
extends RefCounted
## A long ribbon tied to a pole. It hangs down in still air and streams out in a gust.

const STEPS := 8
const HANGING := -1.35
const STREAMING := 0.12

## 0 where it hangs, 1 where it streams.
var raised := 0.0

var _root: Vector3
var _long: float
var _wide: float
var _phase: float
var _flow: Vector3
var _aside: Vector3
var _bright: Color
var _dark: Color


## [param flow] is which way it streams.
func _init(root: Vector3, flow: Vector3, long: float, wide: float, tone: Color, phase: float) -> void:
	_root = root
	_long = long
	_wide = wide
	_phase = phase
	_flow = flow
	_aside = flow.cross(Vector3.UP).normalized()
	_bright = tone.darkened(0.05)
	_dark = tone.darkened(0.3)


func draw(on: StripMesh, seconds: float) -> void:
	var edges: PackedVector3Array = []
	var colors: PackedColorArray = []
	edges.resize(STEPS * 2 + 2)
	colors.resize(STEPS * 2 + 2)
	var at := _root
	var pace := seconds * lerpf(1.6, 9.0, raised) + _phase
	var steep := lerpf(HANGING, STREAMING, raised)
	var lively := lerpf(0.16, 0.42, raised)
	var stride := _long / STEPS
	for step in STEPS + 1:
		var share := float(step) / STEPS
		var angle := steep + sin(pace - share * 7.0) * share * lively - share * 0.25 * raised
		var way := _flow * cos(angle) + Vector3.UP * sin(angle) + _aside * (sin(pace * 0.61 - share * 5.0) * share * 0.3)
		var twist := share * 1.6 + 0.5 * sin(pace * 0.4 - share * 3.0)
		var across := (_aside * cos(twist) + way.cross(_aside) * sin(twist)) * (_wide * (0.5 if step < STEPS else 0.18))
		edges[step * 2] = at - across
		edges[step * 2 + 1] = at + across
		# Painted light: brighter where a fold turns to the sky.
		var tone := _dark.lerp(_bright, absf(cos(twist) * cos(angle)))
		colors[step * 2] = tone
		colors[step * 2 + 1] = tone
		at += way * stride
	on.add_band(edges, colors)
