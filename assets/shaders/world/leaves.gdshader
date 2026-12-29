shader_type spatial;
render_mode cull_disabled, specular_disabled;
// Clumps of leaves that face the camera but are lit as one round canopy, so that a tree
// reads as soft painted masses. INSTANCE_CUSTOM.rgb is the direction out of the canopy.
// COLOR.r is how far its branch gives way to the wind, for a clump of size 1, and COLOR.g is
// 1 where leaves have the other colours. Where they step aside, COLOR.gba is instead the place
// from which their distance counts.

#include "res://assets/shaders/toon.gdshaderinc"
#include "res://assets/shaders/wind.gdshaderinc"
#include "res://assets/shaders/world/distant.gdshaderinc"

uniform sampler2D leaves : filter_linear_mipmap, repeat_disable;
uniform vec4 shade : source_color = vec4(0.72, 0.30, 0.38, 1.0);
uniform vec4 bright : source_color = vec4(1.0, 0.68, 0.52, 1.0);
uniform vec4 other_shade : source_color = vec4(0.72, 0.30, 0.38, 1.0);
uniform vec4 other_bright : source_color = vec4(1.0, 0.68, 0.52, 1.0);

varying vec3 outward;
varying float depth;
varying float turned;
varying vec3 seen_at;

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	float size = length(MODEL_MATRIX[0].xyz);
	outward = normalize(INSTANCE_CUSTOM.rgb * 2.0 - 1.0);
	depth = INSTANCE_CUSTOM.a;
	turned = steps_aside > 0.0 ? 0.0 : COLOR.g;
	vec3 lean = wind_lean(origin, TIME);
	float rustle = sin(TIME * 3.1 + dot(origin, vec3(1.7, 2.3, 1.1))) * dot(lean, WIND_TOWARD) * wind_life(origin);
	float turn = INSTANCE_CUSTOM.a * 40.0 + rustle * 0.07;
	mat2 spin = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn)));
	vec2 corner = spin * VERTEX.xy * (has_stepped_aside(COLOR.gba, CAMERA_POSITION_WORLD) ? 0.0 : size);
	vec3 at = origin + INV_VIEW_MATRIX[0].xyz * corner.x + INV_VIEW_MATRIX[1].xyz * corner.y + lean * COLOR.r * size + vec3(0.0, rustle * 0.02 * size, 0.0);
	MODELVIEW_MATRIX = VIEW_MATRIX;
	VERTEX = at;
	NORMAL = outward;
	seen_at = (VIEW_MATRIX * vec4(origin, 1.0)).xyz;
	MODELVIEW_NORMAL_MATRIX = mat3(VIEW_MATRIX);
}

void fragment() {
	vec4 clump = texture(leaves, UV);
	vec3 base = mix(mix(shade.rgb, other_shade.rgb, turned), mix(bright.rgb, other_bright.rgb, turned), clamp(depth * 0.75 + clump.r * 0.45 - 0.1, 0.0, 1.0));
	ALBEDO = base * (0.86 + 0.28 * clump.r);
	ALPHA = clump.a;
	ALPHA_SCISSOR_THRESHOLD = 0.45;
	NORMAL = normalize(mat3(VIEW_MATRIX) * outward);
	SPECULAR = 0.0;
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	// Sunlight coming through the petals, which the canopy hides from bounced light.
	EMISSION = base * vec3(0.18, 0.15, 0.44);
#endif
}

void light() {
	vec3 way = LIGHT_IS_DIRECTIONAL ? sunward(LIGHT, seen_at, VIEW_MATRIX) : LIGHT;
	float facing = dot(NORMAL, way) * 0.5 + 0.5;
	DIFFUSE_LIGHT += LIGHT_IS_DIRECTIONAL ? toon(facing, 1.0, 0.52, 0.16, LIGHT_COLOR) : lamp(facing, ATTENUATION, LIGHT_COLOR);
}
