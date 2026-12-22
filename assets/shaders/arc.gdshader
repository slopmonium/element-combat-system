shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// A blade's sweep. UV.x runs along the arc, UV.y from the inner to the outer edge.

uniform vec4 color : source_color = vec4(1.0);
uniform float progress = 0.0;

void fragment() {
	float head = min(progress * 2.4, 1.0);
	float tail = progress * 1.5 - 0.5;
	float swept = step(UV.x, head) * smoothstep(tail, tail + 0.7, UV.x);
	float edge = smoothstep(0.0, 0.85, UV.y) * smoothstep(1.0, 0.94, UV.y);
	ALBEDO = mix(color.rgb, vec3(1.0), smoothstep(0.72, 0.95, UV.y) * 0.75);
	ALPHA = swept * edge * color.a * (1.0 - smoothstep(0.6, 1.0, progress));
}
