shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Petals adrift around the camera. Each instance wraps through a box, so nothing is spawned.

uniform vec3 box = vec3(26.0, 10.0, 26.0);
uniform float roams = 0.0; // 1 where the land has hills, so that petals go up and down with the camera
uniform vec4 near_color : source_color = vec4(1.0, 0.80, 0.70, 1.0);
uniform vec4 far_color : source_color = vec4(0.94, 0.56, 0.54, 1.0);

varying float shine;

void vertex() {
	vec3 seed = INSTANCE_CUSTOM.rgb;
	vec3 drift = vec3(1.3, -0.42 - seed.y * 0.3, 0.7) * TIME;
	drift += vec3(sin(TIME * 0.9 + seed.x * 20.0), sin(TIME * 1.3 + seed.z * 20.0) * 0.4, cos(TIME * 0.8 + seed.y * 20.0)) * 0.7;
	vec3 middle = vec3(CAMERA_POSITION_WORLD.x, mix(4.4, CAMERA_POSITION_WORLD.y + 1.5, roams), CAMERA_POSITION_WORLD.z);
	vec3 at = middle + (fract((seed * box + drift - middle) / box) - 0.5) * box;
	float a = TIME * (1.5 + seed.x * 2.0) + seed.z * 20.0;
	float b = TIME * (1.1 + seed.y) + seed.x * 20.0;
	mat3 tumble = mat3(vec3(cos(a), 0.0, -sin(a)), vec3(0.0, 1.0, 0.0), vec3(sin(a), 0.0, cos(a)));
	tumble *= mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, cos(b), sin(b)), vec3(0.0, -sin(b), cos(b)));
	float fade = smoothstep(0.5, 0.42, abs(at.x - middle.x) / box.x) * smoothstep(0.5, 0.42, abs(at.z - middle.z) / box.z);
	fade *= smoothstep(2.0, 5.0, distance(at, CAMERA_POSITION_WORLD));
	shine = 0.5 + 0.5 * (tumble * vec3(0.0, 0.0, 1.0)).y;
	MODELVIEW_MATRIX = VIEW_MATRIX;
	VERTEX = at + tumble * VERTEX * (0.6 + seed.z * 0.7) * fade;
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	if (length(vec2(p.x * (1.0 + 0.5 * p.y), p.y)) > 0.95) {
		discard;
	}
	ALBEDO = mix(far_color.rgb, near_color.rgb, shine);
}
