shader_type spatial;
render_mode unshaded, shadows_disabled;
// Still water under the open sky. COLOR.r is how deep it is, in metres.

global uniform vec4 regime_color : source_color;
global uniform float regime_strength;

const int RIPPLES = 10;
const float LIFE = 2.2;

uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
// Where rings spread from in x and z, how old they are, and how strong.
uniform vec4 ripples[RIPPLES];
uniform vec4 shallow : source_color = vec4(0.50, 0.60, 0.60, 1.0);
uniform vec4 deep : source_color = vec4(0.12, 0.27, 0.38, 1.0);
uniform vec4 sky_low : source_color = vec4(1.0, 0.80, 0.62, 1.0);
uniform vec4 sky_high : source_color = vec4(0.55, 0.58, 0.80, 1.0);
uniform vec4 bright : source_color = vec4(1.0, 0.95, 0.86, 1.0);

varying float depth;
varying vec3 world;

void vertex() {
	depth = COLOR.r;
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float one = texture(noise, world.xz * 0.055 + vec2(TIME * 0.006, TIME * 0.004)).r;
	float other = texture(noise, world.xz * 0.13 - vec2(TIME * 0.010, -TIME * 0.007)).r;
	float swell = one + other - 1.0;
	float rings = 0.0;
	for (int index = 0; index < RIPPLES; index++) {
		vec4 ring = ripples[index];
		float share = ring.z / LIFE;
		if (ring.w > 0.0 && share < 1.0) {
			float away = distance(world.xz, ring.xy) - 0.12 - ring.z * 1.05;
			float trail = distance(world.xz, ring.xy) - ring.z * 0.62;
			rings += (exp(-away * away * 90.0) + 0.6 * exp(-trail * trail * 120.0)) * ring.w * (1.0 - share) * (1.0 - share);
		}
	}
	float slant = 1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0);
	float mirror = clamp(0.14 + 0.72 * slant * slant * slant + swell * 0.16 + rings * 0.35, 0.0, 0.9);
	vec3 sky = mix(sky_high.rgb, sky_low.rgb, clamp(slant * 1.1 + swell * 0.9, 0.0, 1.0));
	sky = mix(sky, sky * (0.55 + regime_color.rgb * 0.75), regime_strength * 0.5);
	vec3 color = mix(mix(shallow.rgb, deep.rgb, smoothstep(0.02, 0.5, depth)), sky, mirror);
	// Light that lies on it in flat patches, and a thin line where it ends.
	float patches = smoothstep(0.16, 0.20, swell) * 0.16 * smoothstep(0.1, 0.3, depth);
	float line = smoothstep(0.055, 0.035, depth + swell * 0.03) * 0.5;
	color = mix(color, bright.rgb, clamp(patches + line + smoothstep(0.32, 0.55, rings) * 0.6, 0.0, 0.85));
	ALBEDO = color;
	ALPHA = smoothstep(-0.012, 0.012, depth) * clamp(0.40 + depth * 0.95 + mirror * 0.4 + line, 0.0, 0.96);
}
