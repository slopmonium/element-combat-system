shader_type spatial;
render_mode specular_disabled;
// Whatever Tarry is built of: stone, plaster, timber, slate, earth, bark and metal, each with
// relief from its own scan. A vertex's alpha says which, as in tarry_stuff.gd. The pattern
// follows the texture coordinates, one unit for each metre, so it stays with the thing.

#include "res://assets/shaders/toon.gdshaderinc"
#include "res://assets/shaders/wind.gdshaderinc"
#include "res://assets/shaders/world/surface.gdshaderinc"

uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2DArray scans : hint_default_black, repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec4 moss : source_color = vec4(0.30, 0.46, 0.44, 1.0);
uniform float give = 0.0; // how far it leans in the wind, for each metre of height squared

// For each kind: the scan's layer and span in metres, how deep its relief is, and how much of
// the scan's own light and dark shows.
const vec4 SCAN[10] = {
	vec4(1.0, 3.0, 0.0, 0.0), vec4(0.0, 3.4, 1.0, 1.0), vec4(1.0, 3.2, 0.9, 1.0), vec4(2.0, 1.9, 0.9, 1.25), vec4(3.0, 7.4, 1.0, 1.5),
	vec4(4.0, 6.0, 1.0, 1.35), vec4(5.0, 1.8, 1.2, 1.4), vec4(1.0, 3.0, 0.0, 0.0), vec4(0.0, 2.0, 0.25, 0.4), vec4(0.0, 2.0, 0.2, 0.3)
};
// How much its tone varies from place to place, how much moss grows on it, and whether it is metal.
const vec3 WORN[10] = {
	vec3(0.04, 0.0, 0.0), vec3(0.20, 0.45, 0.0), vec3(0.12, 0.0, 0.0), vec3(0.16, 0.35, 0.0), vec3(0.20, 0.75, 0.0),
	vec3(0.18, 0.30, 0.0), vec3(0.18, 0.5, 0.0), vec3(0.0, 0.0, 0.9), vec3(0.08, 0.0, 0.7), vec3(0.06, 0.0, 1.0)
};

varying flat vec4 scanned;
varying flat vec3 worn;
varying float upward;
varying vec3 seen_at;

void vertex() {
	int kind = clamp(int(round(10.0 - COLOR.a * 10.0)), 0, 9);
	scanned = SCAN[kind];
	worn = WORN[kind];
	if (give > 0.0) {
		VERTEX += transpose(mat3(MODEL_MATRIX)) * wind_lean((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz, TIME) * give * VERTEX.y * VERTEX.y;
	}
	upward = normalize(MODEL_NORMAL_MATRIX * NORMAL).y;
	seen_at = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// Turns a lean along the pattern's own axes into one the camera sees.
vec3 leaning(vec2 lean, vec3 at, vec2 uv) {
	vec3 right = dFdx(at);
	vec3 up = dFdy(at);
	vec2 along = dFdx(uv);
	vec2 across = dFdy(uv);
	float turned = sign(along.x * across.y - across.x * along.y);
	return (normalize(right * across.y - up * along.y + 1e-9) * lean.x + normalize(up * along.x - right * across.x + 1e-9) * lean.y) * turned;
}

void fragment() {
	vec4 patches = texture(noise, UV * 0.09);
	vec4 detail = texture(noise, UV * 0.33);
	vec3 color = painted(COLOR.rgb) * (1.0 - worn.x + worn.x * 2.0 * (patches.r * 0.6 + detail.a * 0.4));
	float growth = smoothstep(0.45, 0.9, upward + (patches.r - 0.5) * 1.1) * worn.y * smoothstep(-0.3, 0.4, upward);
	if (surface_detail > 0.0 && scanned.w > 0.0) {
		Relief relief = relief_on_ground(texture(scans, vec3(UV / scanned.y, scanned.x)));
		float shown = surface_detail * (1.0 - growth * 0.6);
		color = weathered(color, relief, shown * scanned.w);
		NORMAL = normalize(NORMAL + leaning(relief.lean.xz, VERTEX, UV) * scanned.z * shown);
	}
	METALLIC = worn.z * surface_detail * 0.3;
	ROUGHNESS = mix(0.9, 0.4, worn.z * surface_detail);
	ALBEDO = mix(color, moss.rgb * (0.7 + 0.6 * detail.a), growth);
	SPECULAR = 0.0;
}

void light() {
	vec3 way = LIGHT_IS_DIRECTIONAL ? sunward(LIGHT, seen_at, VIEW_MATRIX) : LIGHT;
	float facing = dot(NORMAL, way) * 0.5 + 0.5;
	DIFFUSE_LIGHT += LIGHT_IS_DIRECTIONAL ? toon(facing, ATTENUATION, 0.52, 0.11, LIGHT_COLOR) * modelled(facing, surface_detail) : lamp(facing, ATTENUATION, LIGHT_COLOR);
	SPECULAR_LIGHT += gleam(NORMAL, way, VIEW, 0.75) * worn.z * surface_detail * 0.5 * ATTENUATION * LIGHT_COLOR / PI;
}
