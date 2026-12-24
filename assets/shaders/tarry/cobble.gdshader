shader_type spatial;
render_mode specular_disabled;
// Cobbles laid in rows, worn round, with moss between them. They are wet from a rain that
// never finished falling, and the star is mirrored in the wet patches.

#include "res://assets/shaders/toon.gdshaderinc"
#include "res://assets/shaders/world/surface.gdshaderinc"

global uniform float surface_wetness;

uniform sampler2D noise : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D broad_noise : repeat_enable, filter_linear_mipmap; // the same picture, for patterns too large to need sharpening
uniform sampler2D scan : hint_default_black, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float span = 1.9; // metres until the scan repeats
uniform vec4 stone : source_color = vec4(0.53, 0.50, 0.61, 1.0);
uniform vec4 joint : source_color = vec4(0.27, 0.25, 0.35, 1.0);
uniform vec4 moss : source_color = vec4(0.30, 0.46, 0.44, 1.0);
uniform float course = 0.46; // metres across a row
uniform float model = 1.0; // how many times larger the real thing is, for a small model of it

varying vec3 world;
varying vec3 seen_at;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(41.3, 289.1))) * 4375.85);
}

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	seen_at = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world.xz * model;
	vec4 broad = texture(broad_noise, p * 0.041);
	vec4 fine = texture(noise, p * 0.31);
	// Rows bend a little, slowly enough that no stone is torn.
	vec2 at = p + vec2(sin(p.y * 0.21) * 0.3, sin(p.x * 0.33 + p.y * 0.07) * 0.16 + sin(p.x * 0.9) * 0.035);
	at += (texture(broad_noise, p * 0.11).rg - 0.5) * 0.08; // no two edges are the same
	float row = floor(at.y / course);
	float wide = course * mix(1.0, 1.6, hash(vec2(row, 3.0)));
	float run = at.x / wide + hash(vec2(row, 7.0));
	vec2 cell = vec2(floor(run), row);
	vec2 within = vec2(fract(run) - 0.5, fract(at.y / course) - 0.5) * 2.0;
	// Rounded tops, higher in the middle, some worn smaller than others.
	float tone = hash(cell);
	vec2 worn = pow(abs(within) * mix(1.0, 1.10, hash(cell + 5.0)), vec2(3.4));
	float dome = 1.0 - sqrt(worn.x + worn.y);
	float far = smoothstep(0.25, 1.1, fwidth(at.y / course) * 2.0);
	float top = mix(smoothstep(0.02, 0.2, dome), 0.82, far);

	vec3 color = stone.rgb * mix(0.84 + 0.30 * tone, 1.0, far) * (0.86 + 0.28 * broad.r);
	color = mix(color, color * vec3(0.90, 0.97, 1.10), hash(cell + 9.0) * 0.7 * (1.0 - far));
	color *= 0.95 + 0.1 * fine.b;
	vec3 lean = vec3(within.x, 0.0, within.y) * (1.0 - top) * 0.6 * (1.0 - far);
	float wet = smoothstep(0.54, 0.64, texture(broad_noise, p * 0.021).r) * mix(0.8, 1.0, surface_wetness);
	if (surface_detail > 0.0) {
		// Every stone shows another piece of the scan.
		vec2 piece = p / span;
		Relief relief = relief_on_ground(textureGrad(scan, piece + vec2(hash(cell + 3.0), hash(cell + 5.0)), dFdx(piece), dFdy(piece)));
		color = weathered(color, relief, surface_detail);
		lean += relief.lean * surface_detail * 0.8 * top;
	}
	// Moss and earth between the stones, and over them where nobody walks.
	float grown = smoothstep(0.44, 0.62, broad.a * 0.6 + fine.r * 0.4);
	vec3 between = mix(joint.rgb, moss.rgb * (0.55 + 0.5 * fine.a), grown * 0.85);
	color = mix(between, color, top);
	color = mix(color, moss.rgb * (0.7 + 0.6 * fine.a), grown * smoothstep(0.55, 0.15, dome) * 0.5);

	color *= 1.0 - wet * 0.26;
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(lean * (1.0 - wet * 0.8), 0.0)).xyz);
	ALBEDO = color;
	ROUGHNESS = mix(0.85, mix(0.22, 0.05, surface_wetness), wet);
	METALLIC = 0.0;
	SPECULAR = wet * surface_wetness * 0.6;
}

void light() {
	vec3 way = LIGHT_IS_DIRECTIONAL ? sunward(LIGHT, seen_at, VIEW_MATRIX) : LIGHT;
	float facing = dot(NORMAL, way) * 0.5 + 0.5;
	if (LIGHT_IS_DIRECTIONAL) {
		DIFFUSE_LIGHT += toon(facing, ATTENUATION, 0.52, 0.16, LIGHT_COLOR) * modelled(facing, surface_detail);
		SPECULAR_LIGHT += gleam(NORMAL, way, VIEW, max(ROUGHNESS, 0.22)) * (1.0 - ROUGHNESS) * 0.55 * smoothstep(0.15, 0.65, ATTENUATION) * LIGHT_COLOR / PI;
	} else {
		DIFFUSE_LIGHT += lamp(facing, ATTENUATION, LIGHT_COLOR);
		SPECULAR_LIGHT += gleam(NORMAL, way, VIEW, max(ROUGHNESS, 0.22)) * (1.0 - ROUGHNESS) * 0.4 * ATTENUATION * LIGHT_COLOR / PI;
	}
}
