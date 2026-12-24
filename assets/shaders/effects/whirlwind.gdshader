shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "vortex.gdshaderinc"
// The air of a whirlwind: painted streaks that wind their way up, or the thin veil that they
// wind around. UV.x runs along a streak, or around the veil, and UV.y across the one and up the other.

uniform vec4 color : source_color = vec4(0.45, 0.66, 0.95, 1.0);
uniform vec4 deep : source_color = vec4(0.10, 0.27, 0.52, 1.0);
uniform float strength = 1.0;
uniform bool veil = false;
// Who rides it, in the world. What passes between them and the camera turns thin.
uniform vec3 rider = vec3(0.0);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;

const float ROUNDS = 1.7;

varying float shown;
varying float seed;

void vertex() {
	seed = COLOR.r;
	if (veil) {
		float around = UV.x * TAU;
		VERTEX = in_vortex(UV.y, around, 0.82);
		NORMAL = normalize(vec3(-sin(around), -0.25, -cos(around)));
		shown = smoothstep(0.0, 0.08, UV.y) * smoothstep(1.0, 0.72, UV.y);
	} else {
		// Each climbs from the foot to the crown, again and again.
		float length_up = mix(0.14, 0.34, COLOR.b);
		float climbed = fract(COLOR.r * 7.3 + flow * mix(0.55, 1.05, COLOR.g)) * (1.0 + length_up) - length_up * (1.0 - UV.x);
		float around = COLOR.r * TAU * 5.0 + flow * SPIN + climbed * ROUNDS * TAU;
		float out_from = mix(0.78, 1.22, COLOR.g);
		VERTEX = in_vortex(climbed, around, out_from);
		float wide = mix(0.04, 0.16, COLOR.a) * (1.0 + 1.6 * clamp(climbed, 0.0, 1.0)) * (1.0 + 1.5 * burst);
		wide *= pow(sin(PI * clamp(UV.x, 0.0, 1.0)), 0.7);
		VERTEX += normalize(vec3(-sin(around) * 0.5, 1.0, -cos(around) * 0.5)) * wide * (UV.y * 2.0 - 1.0);
		shown = smoothstep(0.0, 0.06, climbed) * smoothstep(1.0, 0.86, climbed);
	}
}

// How little is left of it in front of the rider and right before the lens.
float out_of_the_way(vec3 at, mat4 view) {
	vec3 seen = (view * vec4(rider, 1.0)).xyz;
	vec3 look = normalize(at);
	float beside = length(seen - look * dot(seen, look));
	float before = smoothstep(-0.4, 0.4, at.z - seen.z);
	return mix(1.0, mix(0.10, 1.0, smoothstep(0.7, 1.7, beside)), before) * smoothstep(1.2, 3.4, -at.z);
}

void fragment() {
	float left = out_of_the_way(VERTEX, VIEW_MATRIX);
	if (veil) {
		float rim = 1.0 - abs(dot(normalize(NORMAL), VIEW));
		float streaks = texture(noise, vec2(UV.x * 2.0 - flow * 0.9 - UV.y * ROUNDS, UV.y * 0.8 - flow * 0.35)).b;
		float torn = smoothstep(0.46, 0.72, streaks + rim * 0.12);
		ALBEDO = mix(color.rgb, vec3(1.0), torn * 0.55);
		ALPHA = (torn * 0.34 + 0.16 * pow(rim, 2.0)) * shown * strength * left * (1.0 - burst);
	} else {
		float across = abs(UV.y * 2.0 - 1.0);
		float torn = texture(noise, vec2(UV.x * 0.9 - flow * 0.8 + seed * 9.0, UV.y * 0.22 + seed * 3.0)).b;
		float body = smoothstep(1.0, 0.80, across + (torn - 0.5) * 0.35);
		float core = smoothstep(0.62, 0.40, across + (torn - 0.5) * 0.4);
		ALBEDO = mix(deep.rgb, mix(color.rgb, vec3(1.12), core), smoothstep(1.0, 0.70, across));
		ALPHA = body * shown * strength * left * mix(0.72, 0.96, core) * (1.0 - burst * burst);
	}
}
