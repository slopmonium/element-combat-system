shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
// An idea made visible: an emblem that flies in, flares and fades.

uniform vec4 color : source_color = vec4(1.0);
uniform sampler2D emblem : filter_linear_mipmap, repeat_disable;
uniform float progress = 0.0;
uniform float aside = 0.0; // how far to the side of the screen it starts, in its own sizes

void vertex() {
	float size = length(MODEL_MATRIX[0].xyz);
	float arrived = 1.0 - pow(1.0 - min(progress / 0.45, 1.0), 3.0);
	float flare = 1.0 + smoothstep(0.55, 1.0, progress) * 0.7;
	vec4 at = VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0);
	at.x += aside * size * (1.0 - arrived * 0.72);
	at.xy += VERTEX.xy * size * flare * (0.6 + 0.4 * arrived);
	POSITION = PROJECTION_MATRIX * at;
}

void fragment() {
	vec2 at = (UV - 0.5) * 1.5 + 0.5;
	float inside = step(0.0, at.x) * step(at.x, 1.0) * step(0.0, at.y) * step(at.y, 1.0);
	float shape = texture(emblem, at).a * inside;
	float around = textureLod(emblem, clamp(at, 0.0, 1.0), 4.0).a * smoothstep(1.0, 0.3, length(UV * 2.0 - 1.0));
	ALBEDO = mix(color.rgb * 0.7, mix(color.rgb * 1.5, vec3(1.5), 0.28), shape);
	ALPHA = clamp(shape + around * 0.75, 0.0, 1.0) * color.a * smoothstep(0.0, 0.1, progress) * (1.0 - smoothstep(0.6, 1.0, progress));
}
