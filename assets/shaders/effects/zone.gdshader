shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// The seal of a lingering area: rings, a turning hexagon and the emblem that made it.

uniform vec4 color : source_color = vec4(1.0);
uniform sampler2D emblem : filter_linear_mipmap, repeat_disable;
uniform float pulse = 0.0;
uniform float opened = 1.0;

float line(float value, float width) {
	float soft = fwidth(value) * 1.2 + 0.0005;
	return 1.0 - smoothstep(width, width + soft, abs(value));
}

vec2 turned(vec2 p, float angle) {
	return mat2(vec2(cos(angle), sin(angle)), vec2(-sin(angle), cos(angle))) * p;
}

float hexagon(vec2 p) {
	p = abs(p);
	return max(p.x * 0.866 + p.y * 0.5, p.y);
}

void fragment() {
	vec2 p = (UV * 2.0 - 1.0) / max(opened, 0.01);
	float away = length(p);
	float angle = atan(p.y, p.x) / TAU;
	float marks = max(line(away - 0.965, 0.012), line(away - 0.90, 0.004));
	marks = max(marks, line(away - 0.932, 0.014) * step(0.55, fract((angle + TIME * 0.012) * 48.0)));
	float ring = step(away, 0.885);
	marks = max(marks, line(hexagon(turned(p, TIME * 0.12)) - 0.70, 0.007) * ring);
	marks = max(marks, line(hexagon(turned(p, PI / 6.0 - TIME * 0.12)) - 0.70, 0.004) * ring);
	marks = max(marks, max(line(away - 0.40, 0.006), line(away - 0.37, 0.003)));
	vec2 at = p / 0.52 + 0.5;
	float inside = step(0.0, at.x) * step(at.x, 1.0) * step(0.0, at.y) * step(at.y, 1.0);
	marks = max(marks, texture(emblem, at).a * inside * 0.8);
	float wave = smoothstep(0.35, 0.0, abs(away - (1.0 - pulse))) * pulse;
	float wash = 0.10 + 0.20 * smoothstep(0.45, 1.0, away);
	ALBEDO = mix(color.rgb * 0.85, mix(color.rgb, vec3(1.0), 0.18) * 1.25, clamp(marks + wave * 0.5, 0.0, 1.0));
	ALPHA = clamp(marks * 0.95 + wash + wave * 0.5, 0.0, 1.0) * color.a * step(away, 0.98);
}
