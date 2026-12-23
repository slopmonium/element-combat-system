shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// A rush of light upward, in two colours that wind around each other.

uniform vec4 color : source_color = vec4(1.0);
uniform vec4 second_color : source_color = vec4(1.0);
uniform float progress = 0.0;
// How far the light has run, which goes on at one speed however long the pillar stands.
uniform float flow = 0.0;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;

void vertex() {
	float burst = 1.0 - pow(1.0 - min(flow, 1.0), 4.0);
	VERTEX.xz *= mix(1.25, 0.55, smoothstep(0.25, 1.0, progress)) * (0.4 + 0.6 * burst);
}

void fragment() {
	float up = 1.0 - UV.y;
	float streaks = texture(noise, vec2(UV.x * 2.0 + up * 0.25, up * 0.16 - flow * 0.9)).b;
	float wind = 0.5 + 0.5 * sin((UV.x * 2.0 + up * 1.2 - flow * 1.6) * TAU);
	float body = smoothstep(0.38, 0.62, streaks + (1.0 - up) * 0.32 - progress * 0.22);
	ALBEDO = mix(mix(color.rgb, second_color.rgb, smoothstep(0.42, 0.58, wind)) * 1.25, vec3(1.6), smoothstep(0.62, 0.8, streaks) * 0.8 + smoothstep(0.2, 0.0, up) * 0.5);
	ALPHA = body * (1.0 - smoothstep(0.25, 1.0, up)) * color.a * (1.0 - smoothstep(0.45, 1.0, progress));
}
