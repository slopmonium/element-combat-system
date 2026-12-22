shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// A brush stroke of light. UV.x runs along the arc, UV.y from the inner to the outer edge.

uniform vec4 color : source_color = vec4(1.0);
uniform float progress = 0.0;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;

void fragment() {
	float taper = pow(max(sin(PI * UV.x), 0.0), 0.6);
	float inner = 1.0 - 0.74 * taper;
	float depth = (UV.y - inner) / max(1.0 - inner, 0.001);
	float head = progress * 2.8;
	float tail = progress * 1.7 - 0.62;
	float swept = smoothstep(head, head - 0.08, UV.x) * smoothstep(tail, tail + 0.55, UV.x);
	float bristle = texture(noise, vec2(UV.y * 1.3, UV.x * 0.22 - progress * 0.35)).b;
	float body = smoothstep(0.0, 0.18, depth) * smoothstep(0.30, 0.52, bristle * 0.8 + depth * 0.75 - progress * 0.35);
	float hot = smoothstep(0.70, 0.86, depth) * smoothstep(1.0, 0.95, depth);
	float ink = smoothstep(0.945, 0.965, depth);
	vec3 paint = mix(color.rgb * 0.55, color.rgb * 1.35, smoothstep(0.1, 0.7, depth));
	paint = mix(paint, vec3(1.5), hot);
	ALBEDO = mix(paint, color.rgb * 0.22, ink);
	ALPHA = clamp(swept * body, 0.0, 1.0) * color.a * (1.0 - smoothstep(0.65, 1.0, progress));
}
