shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "vortex.gdshaderinc"
// Petals and leaves that a whirlwind picks up from the ground around it and carries along. COLOR
// says for each how it differs from the others.

uniform vec4 near_color : source_color = vec4(1.0, 0.80, 0.72, 1.0);
uniform vec4 far_color : source_color = vec4(0.93, 0.50, 0.54, 1.0);
uniform vec4 leaf_color : source_color = vec4(0.45, 0.62, 0.36, 1.0);
uniform float strength = 1.0;

varying float shine;
varying float leaf;

void vertex() {
	float climbed = fract(COLOR.g * 5.7 + flow * mix(0.30, 0.65, COLOR.r));
	float around = COLOR.r * TAU * 3.0 + COLOR.b * TAU + flow * SPIN * mix(0.55, 0.95, COLOR.a);
	// Down at the ground they come in from afar.
	float out_from = mix(0.75, 1.75, COLOR.b) + 5.0 * COLOR.a * pow(1.0 - climbed, 6.0);
	vec3 at = in_vortex(climbed, around, out_from) + vec3(0.0, 0.08 + 1.5 * burst * COLOR.b, 0.0);
	float a = flow * (6.0 + COLOR.r * 7.0) + COLOR.b * 20.0;
	float b = flow * (5.0 + COLOR.g * 6.0) + COLOR.r * 20.0;
	mat3 tumble = mat3(vec3(cos(a), 0.0, -sin(a)), vec3(0.0, 1.0, 0.0), vec3(sin(a), 0.0, cos(a)));
	tumble *= mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, cos(b), sin(b)), vec3(0.0, -sin(b), cos(b)));
	float size = mix(0.05, 0.115, COLOR.a) * strength * smoothstep(0.0, 0.05, climbed) * smoothstep(1.0, 0.9, climbed);
	size *= smoothstep(0.6, 3.2, -(MODELVIEW_MATRIX * vec4(at, 1.0)).z); // none right before the lens
	shine = 0.5 + 0.5 * (tumble * vec3(0.0, 0.0, 1.0)).y;
	leaf = step(0.78, COLOR.g);
	VERTEX = at + tumble * vec3((UV - 0.5) * 2.0, 0.0) * size;
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	if (length(vec2(p.x * (1.0 + 0.5 * p.y), p.y)) > 0.95) {
		discard;
	}
	ALBEDO = mix(mix(far_color.rgb, near_color.rgb, shine), leaf_color.rgb * (0.75 + 0.5 * shine), leaf);
}
