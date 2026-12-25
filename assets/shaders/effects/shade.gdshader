shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled, fog_disabled;
// The dark spot right underneath a body that floats.

uniform vec4 color : source_color = vec4(0.13, 0.09, 0.19, 0.62);

void fragment() {
	float away = length(UV * 2.0 - 1.0);
	ALBEDO = color.rgb;
	float strength = CURRENT_RENDERER == RENDERER_COMPATIBILITY ? color.a : pow(color.a, 0.4); // mixes light, not colours
	ALPHA = strength * smoothstep(1.0, 0.45, away);
}
