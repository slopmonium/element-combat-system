shader_type spatial;
render_mode cull_disabled, specular_disabled;
// Clumps of leaves that face the camera but are lit as one round canopy, so that a tree
// reads as soft painted masses. INSTANCE_CUSTOM.rgb is the direction out of the canopy.

#include "res://assets/shaders/toon.gdshaderinc"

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
	float sway = sin(TIME * 1.1 + origin.x * 0.7 + origin.z) * 0.10;
	float turn = INSTANCE_CUSTOM.a * 40.0 + sway * 0.6;
	mat2 spin = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn)));
	vec2 corner = spin * VERTEX.xy * size;
	vec3 at = origin + INV_VIEW_MATRIX[0].xyz * corner.x + INV_VIEW_MATRIX[1].xyz * corner.y + vec3(sway * 0.5, 0.0, sway * 0.3);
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
