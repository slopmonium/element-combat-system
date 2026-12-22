shader_type spatial;
render_mode specular_disabled;
// Cobbles laid in rows, wet from a rain that never finished falling. The star is mirrored in
// the wet patches.

#include "res://assets/shaders/toon.gdshaderinc"

uniform sampler2D noise : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec4 stone : source_color = vec4(0.52, 0.49, 0.60, 1.0);
uniform vec4 joint : source_color = vec4(0.36, 0.32, 0.43, 1.0);
uniform float course = 0.56; // metres across a row
uniform float model = 1.0; // how many times larger the real thing is, for a small model of it

varying vec3 world;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(41.3, 289.1))) * 4375.85);
}

varying vec3 seen_at;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	seen_at = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world.xz * model;
	vec4 broad = texture(noise, p * 0.041);
	// Rows bend a little, slowly enough that no stone is torn.
	vec2 at = p + vec2(sin(p.y * 0.21) * 0.3, sin(p.x * 0.33 + p.y * 0.07) * 0.16 + sin(p.x * 0.9) * 0.035);
	float row = floor(at.y / course);
	float wide = course * mix(1.1, 1.7, hash(vec2(row, 3.0)));
	float run = at.x / wide + hash(vec2(row, 7.0));
	vec2 cell = vec2(floor(run), row);
	vec2 within = vec2(fract(run) - 0.5, fract(at.y / course) - 0.5) * 2.0;
	// Rounded tops, higher in the middle.
	float dome = 1.0 - pow(pow(abs(within.x), 3.4) + pow(abs(within.y), 3.4), 0.5);
	float far = smoothstep(0.25, 1.1, fwidth(at.y / course) * 2.0);
	float top = mix(smoothstep(0.02, 0.16, dome), 0.82, far);
	float tone = hash(cell);
	vec3 color = stone.rgb * (0.95 + 0.10 * step(0.6, mix(tone, 0.5, far))) * (0.93 + 0.14 * broad.r);
	color = mix(joint.rgb, color, top);
	vec3 lean = vec3(within.x, 0.0, within.y) * (1.0 - top) * 0.55 * (1.0 - far);
	float wet = smoothstep(0.54, 0.64, texture(noise, p * 0.021).r);
	color *= 1.0 - wet * 0.22;
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(lean * (1.0 - wet * 0.75), 0.0)).xyz);
	ALBEDO = color;
	ROUGHNESS = mix(0.85, 0.22, wet);
	METALLIC = 0.0;
	SPECULAR = 0.0;
}

void light() {
	vec3 way = LIGHT_IS_DIRECTIONAL ? sunward(LIGHT, seen_at, VIEW_MATRIX) : LIGHT;
	float facing = dot(NORMAL, way) * 0.5 + 0.5;
	if (LIGHT_IS_DIRECTIONAL) {
		DIFFUSE_LIGHT += toon(facing, ATTENUATION, 0.52, 0.16, LIGHT_COLOR);
		SPECULAR_LIGHT += gleam(NORMAL, way, VIEW, ROUGHNESS) * (1.0 - ROUGHNESS) * 0.55 * smoothstep(0.15, 0.65, ATTENUATION) * LIGHT_COLOR / PI;
	} else {
		DIFFUSE_LIGHT += lamp(facing, ATTENUATION, LIGHT_COLOR);
		SPECULAR_LIGHT += gleam(NORMAL, way, VIEW, ROUGHNESS) * (1.0 - ROUGHNESS) * 0.4 * ATTENUATION * LIGHT_COLOR / PI;
	}
}
