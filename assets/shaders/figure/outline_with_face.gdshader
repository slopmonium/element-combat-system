shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;
// The ink line of outline.gdshader for figures with a modelled face. Lids, lips and nostrils
// would get lines of their own, so a face says for each point how wide its line is: beside the
// drawn face's square, where UV.x is -1, as -UV.y.

#include "res://assets/shaders/toon.gdshaderinc"

const float BEHIND = 0.0015;

uniform vec4 tint : source_color = vec4(1.0);
uniform float width = 0.0011;

varying vec3 ink;

void vertex() {
	float kind = floor(COLOR.a * 5.0 + 0.5);
	vec3 color = painted(COLOR.rgb) * (kind < 1.5 ? tint.rgb : vec3(1.0));
	ink = kind < 0.5 ? color * 0.6 : color * color * 0.35 + vec3(0.008, 0.004, 0.012);
	float away = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	float fine = kind > 3.5 && kind < 4.5 ? 0.6 : (kind > 2.5 && kind < 3.5 ? 0.7 : 1.0);
	float share = UV.x < -0.5 ? clamp(-UV.y, 0.0, 1.0) : 1.0;
	// Without a line it hides behind the skin.
	VERTEX += NORMAL * mix(-BEHIND, clamp(width * away, 0.0016, 0.007) * fine, share);
}

void fragment() {
	ALBEDO = ink;
}
