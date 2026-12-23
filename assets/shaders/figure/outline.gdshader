shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;
// An ink line in a dark shade of whatever it surrounds, about as wide at any distance. It is
// finer around skin and hair. Lids and lips of a modelled face would get lines of their own, so
// that says for each point how wide its line is: where UV.x is -1, as -UV.y.

#include "res://assets/shaders/figure/paint.gdshaderinc"

uniform vec4 tint : source_color = vec4(1.0);
uniform float width = 0.0011;

varying vec3 ink;

void vertex() {
	float kind = floor(COLOR.a * 5.0 + 0.5);
	float burning = smoothstep(0.004, 0.08, COLOR.a - kind * 0.2);
	vec3 color = painted(COLOR.rgb) * (kind < 1.5 ? mix(chosen(tint.rgb), vec3(1.0), burning) : vec3(1.0));
	ink = kind < 0.5 ? color * 0.6 : color * color * 0.35 + vec3(0.008, 0.004, 0.012);
	float away = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	float fine = kind > 3.5 && kind < 4.5 ? 0.6 : (kind > 2.5 && kind < 3.5 ? 0.7 : 1.0);
	float share = UV.x < -0.5 ? clamp(-UV.y, 0.0, 1.0) : 1.0;
	VERTEX += NORMAL * clamp(width * away, 0.0016, 0.007) * fine * share;
}

void fragment() {
	ALBEDO = deepened(ink);
}
