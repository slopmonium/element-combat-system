shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
// A sharp flash with four long points and four short ones, always facing the camera.

uniform vec4 color : source_color = vec4(1.0);
uniform float progress = 0.0;
uniform float turn = 0.0;

void vertex() {
	mat4 facing = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	float size = length(MODEL_MATRIX[0].xyz) * (0.45 + 0.55 * (1.0 - pow(1.0 - progress, 4.0)));
	MODELVIEW_MATRIX = VIEW_MATRIX * facing * mat4(vec4(size, 0.0, 0.0, 0.0), vec4(0.0, size, 0.0, 0.0), vec4(0.0, 0.0, size, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
}

float points(vec2 p, float reach, float width) {
	p = abs(p) / reach;
	return clamp((width - p.x * p.y * 9.0 - (p.x + p.y) * width) / width, 0.0, 1.0);
}

void fragment() {
	float angle = turn + progress * 0.5;
	vec2 p = (UV - 0.5) * 2.0;
	p = mat2(vec2(cos(angle), sin(angle)), vec2(-sin(angle), cos(angle))) * p;
	float thin = 0.24 * (1.0 - progress * 0.75);
	float shape = points(p, 1.0, thin);
	vec2 q = mat2(vec2(0.7071, 0.7071), vec2(-0.7071, 0.7071)) * p;
	shape = max(shape, points(q, 0.55, thin * 0.8));
	float around = pow(max(1.0 - length(p) * 1.25, 0.0), 2.0) * 0.65;
	ALBEDO = mix(color.rgb * 1.15, vec3(1.6), smoothstep(0.35, 0.85, shape));
	ALPHA = clamp(smoothstep(0.0, 0.12, shape) + around, 0.0, 1.0) * color.a * (1.0 - smoothstep(0.45, 1.0, progress));
}
