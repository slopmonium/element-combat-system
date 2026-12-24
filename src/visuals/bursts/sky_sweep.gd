class_name SkySweep
extends RefCounted
## A gust that sweeps the clouds from the sky, as a ring that widens from overhead to the horizon.
## A sky that has clouds reads it from the global sky_sweep. The light stays as it is.

const NAME := &"sky_sweep"
## Where the ring is when it has passed the horizon, on the flat layer that the clouds lie in.
const BEYOND := 10.0


## [param share] is how far the ring has come, and [param strength] how much of all this shows.
func show_moment(share: float, strength: float) -> void:
	RenderingServer.global_shader_parameter_set(NAME, Vector2(BEYOND * share, strength))


## The clouds are where they were.
func clear() -> void:
	show_moment(0.0, 0.0)
