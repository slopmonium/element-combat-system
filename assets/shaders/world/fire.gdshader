shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// Painted fire: tongues that turn to the camera, in three tones with hard edges. Each tongue is a
// quad whose corners lie together at its root (FireCards). UV says which corner it is, UV2 how wide
// and high the tongue is, and the red of a vertex which part of the noise it takes.

uniform vec4 tint : source_color = vec4(1.0, 0.55, 0.2, 1.0);
uniform vec4 core : source_color = vec4(1.0, 0.93, 0.62, 1.0);
uniform float rage = 1.0; // how much of it is there
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;

varying float seed;
varying float tall;

void vertex() {
	vec3 root = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float size = length(MODEL_MATRIX[1].xyz);
	vec3 seen_from = CAMERA_POSITION_WORLD - root;
	vec3 aside = normalize(vec3(seen_from.z, 0.0001, -seen_from.x));
	seed = COLOR.r;
	tall = UV2.y / UV2.x;
	float high = UV2.y * rage * (0.86 + 0.14 * sin(TIME * (7.0 + seed * 5.0) + seed * 40.0));
	root += (aside * (UV.x - 0.5) * UV2.x * mix(0.6, 1.0, rage) + vec3(0.0, UV.y * high, 0.0)) * size;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(root, 1.0)).xyz;
}

void fragment() {
	float up = UV.y;
	vec2 at = vec2(UV.x * 0.22 + seed * 3.7, up * tall * 0.14 + seed * 5.1);
	float broad = texture(noise, at - vec2(0.0, TIME * 0.42)).b;
	float fine = texture(noise, at * 2.3 - vec2(0.13, TIME * 0.8)).b;
	float across = UV.x * 2.0 - 1.0 + (broad - 0.5) * 1.5 * up;
	// Round at its root, and thinner and thinner toward the tip.
	float wide = sqrt(clamp(up * 7.0, 0.0, 1.0)) * pow(1.0 - up, 0.8) * 0.92;
	float body = wide - abs(across) + (fine - 0.5) * 0.75 * up;
	if (body < 0.04) {
		discard;
	}
	vec3 fire = mix(tint.rgb * vec3(0.86, 0.36, 0.24), tint.rgb, smoothstep(0.13, 0.17, body));
	fire = mix(fire, core.rgb * 1.25, smoothstep(0.36, 0.41, body - up * 0.22));
	ALBEDO = fire;
}
