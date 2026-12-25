shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// A sheltering dome: clear when you look through it, bright at the edge, with a slow lattice.

uniform vec4 color : source_color = vec4(1.0);
uniform float pulse = 0.0;
// How much one sees of it where neither an edge nor a line is, and how white its edge gets.
uniform float body = 0.04;
uniform float paleness = 1.0;

varying float height;

void vertex() {
	height = VERTEX.y;
}

float lattice(vec2 p) {
	vec2 cell = vec2(1.0, 1.7320508);
	vec2 a = mod(p, cell) - cell * 0.5;
	vec2 b = mod(p - cell * 0.5, cell) - cell * 0.5;
	vec2 near = abs(dot(a, a) < dot(b, b) ? a : b);
	return max(near.x, near.x * 0.5 + near.y * 0.8660254);
}

void fragment() {
	float edge = pow(1.0 - abs(dot(NORMAL, VIEW)), 2.2);
	float cells = lattice(vec2(UV.x * 30.0, UV.y * 15.0 - TIME * 0.05));
	float lines = smoothstep(0.445, 0.485, cells);
	float foot = smoothstep(0.55, 0.0, height);
	float sweep = smoothstep(0.10, 0.0, abs(fract(UV.y - TIME * 0.12) - 0.5)) * 0.4;
	ALBEDO = mix(color.rgb * 1.1, vec3(1.35), (edge * 0.45 + lines * 0.2) * paleness);
	ALPHA = clamp(edge * 0.55 + lines * (0.10 + sweep + pulse * 0.4) + foot * 0.35 + body * (1.0 + pulse), 0.0, 0.9) * color.a * step(0.0, height);
}
