shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// The sun as one sees it when looking straight into it: a white disc in a wide glow, with rays that
// shimmer. It always faces the camera.

uniform vec4 color : source_color = vec4(1.0, 0.78, 0.42, 1.0);
uniform float strength = 1.0;
uniform float flow = 0.0;

void vertex() {
	float size = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * size, INV_VIEW_MATRIX[1] * size, INV_VIEW_MATRIX[2] * size, MODEL_MATRIX[3]);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float away = length(p);
	float around = atan(p.y, p.x);
	float rays = 0.5 + 0.5 * sin(around * 7.0 + flow * 0.5) * sin(around * 12.0 - flow * 0.8 + 1.3);
	float disc = smoothstep(0.27, 0.235, away);
	float glow = pow(max(1.0 - away, 0.0), 2.2) * (0.62 + 0.38 * rays);
	float halo = exp(-pow((away - 0.255) * 9.0, 2.0)) * 0.5;
	ALBEDO = mix(color.rgb, vec3(1.0, 0.985, 0.92), clamp(disc + halo + glow * 0.9, 0.0, 1.0));
	ALPHA = clamp(disc + halo + glow * 1.25, 0.0, 1.0) * strength * smoothstep(1.0, 0.9, away);
}
