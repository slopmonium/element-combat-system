shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled;
// A four-pointed flash that always faces the camera.

uniform vec4 color : source_color = vec4(1.0);
uniform float progress = 0.0;
uniform float turn = 0.0;

void vertex() {
	mat4 facing = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	float size = length(MODEL_MATRIX[0].xyz) * (0.35 + 0.65 * (1.0 - pow(1.0 - progress, 3.0)));
	MODELVIEW_MATRIX = VIEW_MATRIX * facing * mat4(vec4(size, 0.0, 0.0, 0.0), vec4(0.0, size, 0.0, 0.0), vec4(0.0, 0.0, size, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float c = cos(turn);
	float s = sin(turn);
	p = mat2(vec2(c, s), vec2(-s, c)) * p;
	float falloff = max(1.0 - length(p), 0.0);
	float rays = 0.035 / (abs(p.x) * abs(p.y) * 6.0 + 0.03);
	float core = smoothstep(0.35, 0.0, length(p));
	float glow = clamp((rays + core) * falloff, 0.0, 1.0);
	ALBEDO = mix(color.rgb, vec3(1.0), core);
	ALPHA = glow * color.a * (1.0 - smoothstep(0.4, 1.0, progress));
}
