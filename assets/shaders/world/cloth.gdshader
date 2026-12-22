shader_type spatial;
render_mode cull_disabled, specular_disabled;
// A hanging banner in the wind, woven with an emblem.

#include "res://assets/shaders/toon.gdshaderinc"
#include "res://assets/shaders/wind.gdshaderinc"

uniform vec4 color : source_color = vec4(0.6, 0.5, 0.3, 1.0);
uniform vec4 thread : source_color = vec4(0.93, 0.87, 0.74, 1.0);
uniform sampler2D emblem : filter_linear_mipmap, repeat_disable;
uniform float aspect = 2.0; // height over width
uniform float glow = 0.0;
uniform float phase = 0.0;
uniform float wave = 1.0; // less for cloth whose mesh already moves

varying float fold;

void vertex() {
	float down = UV.y;
	float swing = sin(TIME * 1.7 + down * 5.0 + UV.x * 1.6 + phase) + 0.5 * sin(TIME * 2.9 + down * 9.0 - UV.x * 3.0 + phase);
	float strength = wave * wind_gust(MODEL_MATRIX[3].xyz, TIME) * 1.5;
	fold = swing * down;
	VERTEX.z += swing * down * 0.085 * strength;
	VERTEX.x += sin(TIME * 1.1 + phase) * down * down * 0.06 * strength;
	NORMAL = normalize(NORMAL + vec3(-cos(TIME * 1.7 + down * 5.0 + UV.x * 1.6 + phase) * 0.35 * down, 0.12, 0.0));
}

void fragment() {
	// A notched hem and a border of thread.
	float notch = 1.0 - 0.09 * (1.0 - abs(UV.x - 0.5) * 2.0);
	if (UV.y > notch) {
		discard;
	}
	vec2 from_edge = vec2(0.5 - abs(UV.x - 0.5), min(UV.y, notch - UV.y) * aspect);
	float border = 1.0 - smoothstep(0.012, 0.02, abs(min(from_edge.x, from_edge.y) - 0.07));
	vec2 at = (UV - vec2(0.5, 0.42)) * vec2(1.0, aspect) / 0.62 + 0.5;
	float inside = step(0.0, at.x) * step(at.x, 1.0) * step(0.0, at.y) * step(at.y, 1.0);
	float woven = max(texture(emblem, FRONT_FACING ? at : vec2(1.0 - at.x, at.y)).a * inside, border * 0.8);
	ALBEDO = mix(color.rgb * (0.92 + fold * 0.12), thread.rgb, woven);
	EMISSION = color.rgb * glow * (0.25 + woven * 0.9);
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	SPECULAR = 0.0;
}

void light() {
	DIFFUSE_LIGHT += LIGHT_IS_DIRECTIONAL ? toon(dot(NORMAL, LIGHT) * 0.5 + 0.62, ATTENUATION, 0.5, 0.12, LIGHT_COLOR) : lamp(dot(NORMAL, LIGHT) * 0.5 + 0.62, ATTENUATION, LIGHT_COLOR);
}
