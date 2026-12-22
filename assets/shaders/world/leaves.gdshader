shader_type spatial;
render_mode cull_disabled, specular_disabled;
// Clumps of leaves that face the camera but are lit as one round canopy, so that a tree
// reads as soft painted masses. INSTANCE_CUSTOM.rgb is the direction out of the canopy.
// COLOR.r is how far its branch gives way to the wind, for a clump of size 1.

#include "res://assets/shaders/toon.gdshaderinc"
#include "res://assets/shaders/wind.gdshaderinc"

uniform sampler2D leaves : filter_linear_mipmap, repeat_disable;
uniform vec4 shade : source_color = vec4(0.72, 0.30, 0.38, 1.0);
uniform vec4 bright : source_color = vec4(1.0, 0.68, 0.52, 1.0);

varying vec3 outward;
varying float depth;

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	float size = length(MODEL_MATRIX[0].xyz);
	outward = normalize(INSTANCE_CUSTOM.rgb * 2.0 - 1.0);
	depth = INSTANCE_CUSTOM.a;
	vec3 lean = wind_lean(origin, TIME);
	float rustle = sin(TIME * 3.1 + dot(origin, vec3(1.7, 2.3, 1.1))) * dot(lean, WIND_TOWARD);
	float turn = INSTANCE_CUSTOM.a * 40.0 + rustle * 0.07;
	mat2 spin = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn)));
	vec2 corner = spin * VERTEX.xy * size;
	vec3 at = origin + INV_VIEW_MATRIX[0].xyz * corner.x + INV_VIEW_MATRIX[1].xyz * corner.y + lean * COLOR.r * size + vec3(0.0, rustle * 0.02 * size, 0.0);
	MODELVIEW_MATRIX = VIEW_MATRIX;
	VERTEX = at;
	NORMAL = outward;
	MODELVIEW_NORMAL_MATRIX = mat3(VIEW_MATRIX);
}

void fragment() {
	vec4 clump = texture(leaves, UV);
	vec3 base = mix(shade.rgb, bright.rgb, clamp(depth * 0.75 + clump.r * 0.45 - 0.1, 0.0, 1.0));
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
	DIFFUSE_LIGHT += LIGHT_IS_DIRECTIONAL ? toon(dot(NORMAL, LIGHT) * 0.5 + 0.5, 1.0, 0.52, 0.16, LIGHT_COLOR) : lamp(dot(NORMAL, LIGHT) * 0.5 + 0.5, ATTENUATION, LIGHT_COLOR);
}
