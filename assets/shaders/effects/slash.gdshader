shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// A brush stroke of light. UV.x runs the way the weapon goes, UV.y from the inner to the
// outer edge of an arc, or from side to side of a straight stroke.

uniform vec4 color : source_color = vec4(1.0);
uniform float progress = 0.0;
uniform bool straight = false;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;

void fragment() {
	float head = progress * 2.8;
	float tail = progress * 1.7 - 0.62;
	float swept = smoothstep(head, head - 0.08, UV.x) * smoothstep(tail, tail + 0.55, UV.x);
	float bristle = texture(noise, vec2(UV.y * 1.3, UV.x * 0.22 - progress * 0.35)).b;
	float depth; // from where the stroke is thin to where it is brightest
	float hot;
	float ink;
	if (straight) {
		// Widens slowly and ends in a point.
		float width = smoothstep(0.0, 0.8, UV.x) * smoothstep(1.0, 0.8, UV.x);
		depth = 1.0 - abs(UV.y * 2.0 - 1.0) / max(width, 0.001);
		hot = smoothstep(0.74, 0.90, depth);
		ink = smoothstep(0.24, 0.16, depth);
	} else {
		float taper = pow(max(sin(PI * UV.x), 0.0), 0.6);
		float inner = 1.0 - 0.74 * taper;
		depth = (UV.y - inner) / max(1.0 - inner, 0.001);
		hot = smoothstep(0.70, 0.86, depth) * smoothstep(1.0, 0.95, depth);
		ink = smoothstep(0.945, 0.965, depth);
	}
	float body = smoothstep(0.0, 0.18, depth) * smoothstep(0.30, 0.52, bristle * 0.8 + depth * 0.75 - progress * 0.35);
	vec3 paint = mix(color.rgb * 0.55, color.rgb * 1.35, smoothstep(0.1, 0.7, depth));
	paint = mix(paint, vec3(1.5), hot);
	ALBEDO = mix(paint, color.rgb * 0.22, ink);
	ALPHA = clamp(swept * body, 0.0, 1.0) * color.a * (1.0 - smoothstep(0.65, 1.0, progress));
}
