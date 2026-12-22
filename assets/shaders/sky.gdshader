shader_type sky;
// Dusk, tinted by whoever rules.

uniform vec4 high : source_color = vec4(0.13, 0.11, 0.2, 1.0);
uniform vec4 low : source_color = vec4(0.79, 0.52, 0.42, 1.0);
uniform vec4 ground : source_color = vec4(0.24, 0.18, 0.21, 1.0);
uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 0.0);

void sky() {
	float height = EYEDIR.y;
	vec3 colour = mix(low.rgb, high.rgb, smoothstep(-0.02, 0.42, height));
	colour = mix(colour, tint.rgb, tint.a * smoothstep(0.35, -0.05, height));
	COLOR = mix(ground.rgb, colour, smoothstep(-0.35, 0.01, height));
}
