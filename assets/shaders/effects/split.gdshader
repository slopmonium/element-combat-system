shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// A crack that tears open in the ground with light inside. UV.x runs from side to side, UV.y
// from where it began to its end.

uniform vec4 color : source_color = vec4(1.0);
uniform vec4 deep : source_color = vec4(0.2, 0.08, 0.03, 1.0);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float opened = 0.0; // how far it has torn
uniform float fading = 0.0;

void fragment() {
	float across = abs(UV.x * 2.0 - 1.0);
	float ragged = texture(noise, UV2 * 0.4).a * 0.45;
	float wide = smoothstep(0.0, 0.25, opened * 1.2 - UV.y) * (1.0 - fading * 0.6);
	float depth = wide * (1.0 - ragged) - across; // above 0 it is open
	float glow = smoothstep(0.10, 0.45, depth) * (1.0 - fading);
	vec3 light = mix(color.rgb, vec3(1.6, 1.5, 1.2), smoothstep(0.5, 0.75, depth));
	ALBEDO = mix(deep.rgb * 0.35, light, glow);
	ALPHA = smoothstep(0.0, 0.04, depth) * (1.0 - smoothstep(0.5, 1.0, fading));
}
