shader_type spatial;
render_mode specular_disabled;
// Cut stone, rock and bark: painted grain, relief from a scan, moss where it faces up. The
// grain is fixed to the thing itself, so that it stays in place on what floats. Where trunks step
// aside, INSTANCE_CUSTOM.xyz is the place from which their distance counts.

#include "res://assets/shaders/toon.gdshaderinc"
#include "res://assets/shaders/wind.gdshaderinc"
#include "res://assets/shaders/world/surface.gdshaderinc"
#include "res://assets/shaders/world/distant.gdshaderinc"

uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec4 moss : source_color = vec4(0.52, 0.56, 0.27, 1.0);
uniform float mossiness = 0.55;
uniform float grain = 0.22;
uniform sampler2D scan : hint_default_black, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float span = 3.0; // metres until the scan repeats
uniform float depth = 1.0;
uniform bool rounded = false; // whether the sides of the pattern melt into each other, for what is sculpted
uniform float give = 0.0; // how far it leans in the wind, for each metre of height squared

varying vec3 place;
varying vec3 side;
varying float upward;
varying float metal;

varying vec3 seen_at;

void vertex() {
	vec3 size = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	place = VERTEX * size + MODEL_MATRIX[3].xzx * vec3(1.0, 0.37, 1.7); // no height: that changes as it floats
	if (give > 0.0) {
		vec3 lean = wind_lean((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz, TIME) * give * VERTEX.y * VERTEX.y;
		VERTEX += transpose(mat3(MODEL_MATRIX)) * lean / size.y;
	}
	if (has_stepped_aside(INSTANCE_CUSTOM.xyz, CAMERA_POSITION_WORLD)) {
		VERTEX = vec3(0.0);
	}
	NORMAL = normalize(NORMAL);
	side = NORMAL;
	upward = normalize(MODEL_NORMAL_MATRIX * NORMAL).y;
	metal = 1.0 - COLOR.a;
	seen_at = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// The pattern as it lies on all three sides at once.
vec4 molten(float size) {
	vec3 share = pow(abs(side), vec3(5.0));
	share /= share.x + share.y + share.z;
	return texture(noise, place.zy * size) * share.x + texture(noise, place.xz * size) * share.y + texture(noise, place.xy * size) * share.z;
}

void fragment() {
	vec2 at = abs(side.y) > 0.7 ? place.xz : (abs(side.x) > abs(side.z) ? place.zy : place.xy);
	vec4 patches = rounded ? molten(0.09) : texture(noise, at * 0.09);
	vec4 detail = rounded ? molten(0.33) : texture(noise, at * 0.33);
	vec3 color = painted(COLOR.rgb) * (1.0 - grain + grain * 2.0 * (patches.r * 0.6 + detail.a * 0.4));
	color *= 0.94 + 0.12 * detail.b;
	float growth = smoothstep(0.35, 0.85, upward + (patches.r - 0.5) * 1.3) * mossiness;
	if (surface_detail > 0.0) {
		Relief relief = relief_around(scan, place / span, side);
		float shown = surface_detail * (1.0 - growth * 0.6) * (1.0 - metal);
		color = weathered(color, relief, shown);
		NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(MODEL_NORMAL_MATRIX * relief.lean, 0.0)).xyz * depth * shown);
		METALLIC = metal * surface_detail * 0.3;
		ROUGHNESS = mix(0.9, 0.4, metal * surface_detail);
	}
	ALBEDO = mix(color, moss.rgb * (0.7 + 0.6 * detail.a), growth * COLOR.a);
	SPECULAR = 0.0;
}

void light() {
	vec3 way = LIGHT_IS_DIRECTIONAL ? sunward(LIGHT, seen_at, VIEW_MATRIX) : LIGHT;
	float facing = dot(NORMAL, way) * 0.5 + 0.5;
	DIFFUSE_LIGHT += LIGHT_IS_DIRECTIONAL ? toon(facing, ATTENUATION, 0.52, 0.09, LIGHT_COLOR) * modelled(facing, surface_detail) : lamp(facing, ATTENUATION, LIGHT_COLOR);
	SPECULAR_LIGHT += gleam(NORMAL, way, VIEW, 0.75) * metal * surface_detail * 0.5 * ATTENUATION * LIGHT_COLOR / PI;
}
