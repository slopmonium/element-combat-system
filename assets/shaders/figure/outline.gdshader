shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;
// An ink line in a dark shade of whatever it surrounds, about as wide at any distance.

#include "res://assets/shaders/toon.gdshaderinc"

uniform vec4 tint : source_color = vec4(1.0);
uniform float width = 0.0011;

varying vec3 ink;

void vertex() {
	float kind = floor(COLOR.a * 5.0 + 0.5);
	vec3 color = painted(COLOR.rgb) * (kind < 1.5 ? tint.rgb : vec3(1.0));
	ink = kind < 0.5 ? color * 0.6 : color * color * 0.35 + vec3(0.008, 0.004, 0.012);
	float away = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	VERTEX += NORMAL * clamp(width * away, 0.0022, 0.012);
}

void fragment() {
	ALBEDO = ink;
}
