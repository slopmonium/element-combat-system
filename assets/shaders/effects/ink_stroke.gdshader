shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// A stroke of black ink with a rim of light, made by a broad brush. UV.x runs the way it is
// written.

uniform vec4 color : source_color = vec4(1.0);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float long = 6.0; // its length as so many of its widths
uniform float written = 1.0;
// How far it has torn apart.
uniform float torn = 0.0;
uniform bool facing_camera = false;

const vec3 INK = vec3(0.012, 0.007, 0.022);

void vertex() {
	if (facing_camera) {
		vec3 right = INV_VIEW_MATRIX[0].xyz * length(MODEL_MATRIX[0].xyz);
		vec3 up = INV_VIEW_MATRIX[1].xyz * length(MODEL_MATRIX[1].xyz);
		MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(right, 0.0), vec4(up, 0.0), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	}
}

void fragment() {
	float along = UV.x * long;
	float bristle = texture(noise, vec2(UV.y * 0.9, along * 0.035)).b;
	float blot = texture(noise, vec2(along * 0.11, UV.y * 0.2)).r;
	// It starts blunt, ends dry, and its sides are never straight.
	float side = 1.0 - abs(UV.y * 2.0 - 1.0) - (blot - 0.35) * 0.35;
	float start = along * 1.6 - bristle * 0.9;
	float end = (written * (1.0 + 1.2 / long) - UV.x) * long * 0.8 - bristle * 1.6;
	float inside = min(min(side * 1.6, start), end);
	float dry = smoothstep(0.50, 0.62, bristle + torn * 0.5 + smoothstep(0.75, 1.0, UV.x) * 0.10);
	float body = smoothstep(0.0, 0.06, inside) * (1.0 - dry * smoothstep(0.0, 0.5, torn + smoothstep(0.55, 1.0, UV.x) * 0.5));
	body *= smoothstep(torn * 1.15 - 0.12, torn * 1.15, blot + 0.02 + step(torn, 0.0));
	float rim = smoothstep(0.24, 0.10, inside);
	ALBEDO = mix(INK, color.rgb, clamp(rim + torn * 0.6, 0.0, 1.0));
	ALPHA = clamp(body, 0.0, 1.0);
}
