shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// A column of light that splits into two colours.

uniform vec4 color : source_color = vec4(1.0);
uniform vec4 second_color : source_color = vec4(1.0);
uniform float progress = 0.0;

void fragment() {
	float up = 1.0 - UV.y;
	float strands = 0.55 + 0.45 * sin((UV.x * 3.0 + up * 1.5 - progress * 2.0) * TAU);
	ALBEDO = mix(mix(color.rgb, second_color.rgb, smoothstep(0.4, 0.6, strands)), vec3(1.0), (1.0 - up) * 0.35);
	ALPHA = (1.0 - smoothstep(0.1, 1.0, up)) * color.a * (1.0 - smoothstep(0.3, 1.0, progress));
}
