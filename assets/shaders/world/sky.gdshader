shader_type sky;
// Golden hour: warm at the horizon and around the sun, blue overhead, tinted by whoever rules.

global uniform vec4 regime_color : source_color;
global uniform float regime_strength;
// How far from overhead clouds have been swept away, and from 0 to 1 how much of that shows. See SkySweep.
global uniform vec2 sky_sweep;

uniform vec4 zenith : source_color = vec4(0.23, 0.36, 0.66, 1.0);
uniform vec4 middle : source_color = vec4(0.56, 0.63, 0.83, 1.0);
uniform vec4 low : source_color = vec4(0.98, 0.76, 0.60, 1.0);
uniform vec4 horizon : source_color = vec4(1.0, 0.88, 0.70, 1.0);
uniform vec4 sunlight : source_color = vec4(1.0, 0.86, 0.60, 1.0);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;

void sky() {
	vec3 direction = EYEDIR;
	float height = direction.y;
	float toward = max(dot(direction, LIGHT0_DIRECTION), 0.0);
	vec3 color = mix(horizon.rgb, low.rgb, smoothstep(0.0, 0.07, height));
	color = mix(color, middle.rgb, smoothstep(0.03, 0.22, height));
	color = mix(color, zenith.rgb, smoothstep(0.16, 0.62, height));
	color = mix(color, regime_color.rgb, regime_strength * 0.42 * smoothstep(0.62, 0.0, height));

	// Streaks of high cloud, stretched toward the sun.
	vec2 plane = direction.xz / max(height + 0.12, 0.12);
	float streaks = texture(noise, plane * vec2(0.05, 0.16)).r * 0.65 + texture(noise, plane * vec2(0.13, 0.42)).a * 0.35;
	streaks = smoothstep(0.52, 0.78, streaks) * smoothstep(0.06, 0.3, height) * smoothstep(1.0, 0.45, height);
	float from_middle = length(plane);
	float rim = smoothstep(1.6, 0.0, abs(from_middle - sky_sweep.x)) * smoothstep(0.06, 0.25, height);
	float swept = max(streaks * smoothstep(-1.2, 0.0, from_middle - sky_sweep.x), rim * 0.8);
	streaks = mix(streaks, swept, sky_sweep.y);
	color = mix(color, mix(vec3(1.0, 0.93, 0.88), sunlight.rgb, toward), streaks * 0.5);

	color += sunlight.rgb * (pow(toward, 6.0) * 0.16 + pow(toward, 60.0) * 0.32);
	color = mix(color, vec3(1.0, 0.97, 0.86), smoothstep(0.9975, 0.9985, toward));
	COLOR = color;
}
