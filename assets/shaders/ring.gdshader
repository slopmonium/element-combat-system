shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// A ring that expands over a flat quad.

uniform vec4 color : source_color = vec4(1.0);
uniform float progress = 0.0;
uniform float thickness = 0.16;
uniform float fill = 0.12;

void fragment() {
	float distance_out = length(UV - 0.5) * 2.0;
	float edge = 1.0 - pow(1.0 - progress, 2.5);
	float band = smoothstep(edge - thickness, edge, distance_out) * smoothstep(edge + 0.02, edge, distance_out);
	float inside = step(distance_out, edge) * fill;
	ALBEDO = mix(color.rgb, vec3(1.0), band * 0.35);
	ALPHA = clamp(band + inside, 0.0, 1.0) * color.a * (1.0 - smoothstep(0.45, 1.0, progress)) * step(distance_out, 1.0);
}
