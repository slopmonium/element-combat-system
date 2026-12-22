shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// A spark flying off a blow: white hot at its head, then its own colour, stretched along
// its path. The particle system turns the quad.

uniform float roundness = 0.0; // 1 makes it an ember instead of a streak

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float streak = (1.0 - abs(p.x)) * smoothstep(1.0, 0.2, abs(p.y));
	float ember = 1.0 - length(p);
	float shape = mix(streak, ember, roundness);
	float core = smoothstep(0.45, 0.85, shape);
	ALBEDO = mix(COLOR.rgb * 1.25, vec3(2.4, 2.1, 1.7), core * COLOR.a);
	ALPHA = smoothstep(0.05, 0.4, shape) * COLOR.a;
}
