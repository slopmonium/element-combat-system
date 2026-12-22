shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled, cull_disabled;
// Light around the star, and the trail it drew across the sky. COLOR.r tells them apart:
// 0 is the halo, which turns to the camera, and 1 the trail. UV.y runs along the trail.

uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec4 tint : source_color = vec4(1.0, 0.68, 0.32, 1.0);
uniform vec4 dream : source_color = vec4(0.45, 0.58, 1.0, 1.0);
uniform float awake = 1.0;
uniform float strength = 1.0;

varying float is_trail;
varying float facing;

void vertex() {
	is_trail = COLOR.r;
	if (is_trail < 0.5) {
		MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	} else {
		vec3 out_way = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
		vec3 at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		facing = abs(dot(out_way, normalize(CAMERA_POSITION_WORLD - at)));
	}
}

void fragment() {
	float shown;
	vec3 color = mix(dream.rgb, tint.rgb, awake);
	if (is_trail < 0.5) {
		vec2 at = UV * 2.0 - 1.0;
		float away = length(at);
		float turn = atan(at.y, at.x) / TAU;
		float rays = texture(noise, vec2(turn * 1.0, 0.31)).r * 0.75 + texture(noise, vec2(turn * 2.0, 0.77)).a * 0.25;
		float halo = pow(max(1.0 - away, 0.0), 2.6);
		shown = halo * (0.62 + 0.5 * smoothstep(0.35, 0.85, rays) * smoothstep(0.12, 0.35, away));
		shown *= mix(0.35, 1.0, awake);
	} else {
		float streaks = texture(noise, vec2(UV.x * 2.0, UV.y * 0.2)).r * 0.75 + texture(noise, vec2(UV.x * 4.0, UV.y * 0.35)).a * 0.35;
		float fading = pow(1.0 - UV.y, 1.7) * smoothstep(0.0, 0.05, UV.y);
		shown = smoothstep(0.38, 0.86, streaks) * fading * smoothstep(0.05, 0.75, facing) * 0.75 * awake;
		color = mix(vec3(1.0, 0.86, 0.62), color, smoothstep(0.0, 0.35, UV.y));
		color = mix(color, vec3(0.62, 0.36, 0.72), smoothstep(0.3, 1.0, UV.y));
	}
	ALBEDO = color * strength;
	ALPHA = clamp(shown, 0.0, 1.0);
}
