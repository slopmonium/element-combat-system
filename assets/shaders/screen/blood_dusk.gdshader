shader_type canvas_item;
render_mode unshaded;
#include "line_of_sight.gdshaderinc"
// Sinks the picture into a blood-red dusk that rolls over the ground from one spot. What is dark
// becomes black, so that shadows stand out as shapes, and eyes that glow keep their colour.

uniform sampler2D picture : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D noise : repeat_enable, filter_linear;
// The figure that brings the dusk, wherever this is not clear.
uniform sampler2D kept : hint_default_transparent, repeat_disable, filter_linear;
// Where it comes from, how many metres it has come, and how strong it is, from 0 to 1.
uniform vec3 middle;
uniform float reach = 0.0;
uniform float strength = 1.0;
// How hard the picture is pressed together at the moment of a blow, from 0 to 1.
uniform float shock = 0.0;

// It climbs what stands above the horizon from this many metres on, and is overhead after so
// many more.
const float HORIZON = 8.0;
const float CLIMB = 10.0;

vec3 dyed(float bright) {
	vec3 low = mix(vec3(0.010, 0.000, 0.008), vec3(0.200, 0.008, 0.030), smoothstep(0.05, 0.36, bright));
	vec3 high = mix(vec3(0.560, 0.030, 0.045), vec3(1.000, 0.300, 0.130), smoothstep(0.58, 0.98, bright));
	return mix(low, high, smoothstep(0.26, 0.70, bright));
}

void fragment() {
	vec3 seen = texture(picture, SCREEN_UV).rgb;
	float bright = dot(seen, vec3(0.34, 0.52, 0.14));
	vec3 way = way_through(SCREEN_UV);
	vec3 floor_spot = ground_along(way);
	float rough = texture(noise, floor_spot.xz * 0.05).r - 0.5;
	float away = min(distance(floor_spot.xz, middle.xz) + rough * 2.4, HORIZON) + max(normalize(way).y, 0.0) * CLIMB;
	float behind = reach - away;
	float sunk = smoothstep(0.0, 2.6, behind) * strength;
	float figure = smoothstep(0.25, 0.75, texture(kept, SCREEN_UV).a);

	vec3 dusk = dyed(clamp(bright * mix(1.0, 1.35, shock) - 0.10 * shock, 0.0, 1.0));
	vec2 off = (SCREEN_UV - 0.5) * 2.0;
	dusk *= 1.0 - 0.55 * smoothstep(0.55, 1.45, length(off));
	// Yellow and nothing else: the eyes of the pack.
	float glowing = smoothstep(0.72, 0.92, min(seen.r, seen.g + 0.12)) * smoothstep(0.34, 0.16, seen.b);
	dusk = mix(dusk, seen, glowing);
	// She stays who she is, in the light of it.
	dusk = mix(dusk, mix(seen * vec3(1.30, 0.86, 0.78), dusk, 0.12), figure);

	vec3 shown = mix(seen, dusk, sunk);
	// Its edge glows as it runs over the ground.
	float edge = smoothstep(-0.8, 0.2, behind) * smoothstep(2.4, 0.4, behind) * step(away, HORIZON - 1.0) * (1.0 - figure);
	shown = mix(shown, vec3(0.95, 0.12, 0.06), edge * 0.55 * strength);
	COLOR = vec4(shown, 1.0);
}
