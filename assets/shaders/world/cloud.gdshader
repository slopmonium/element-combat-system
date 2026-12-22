shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// A painted cloud. The texture holds light and shape, and this gives it the hour's colours.

global uniform vec4 regime_color : source_color;
global uniform float regime_strength;

uniform sampler2D atlas : filter_linear_mipmap, repeat_disable;
uniform vec2 cell = vec2(0.0); // which of the 2x2 clouds
uniform float mirrored = 0.0;
uniform float backlight = 0.0; // 1 when the sun is behind it
uniform float haze = 0.3;
uniform vec4 shade : source_color = vec4(0.62, 0.56, 0.78, 1.0);
uniform vec4 body : source_color = vec4(0.97, 0.76, 0.70, 1.0);
uniform vec4 lit : source_color = vec4(1.0, 0.95, 0.84, 1.0);
uniform vec4 air : source_color = vec4(1.0, 0.84, 0.70, 1.0);

void fragment() {
	vec2 at = vec2(mix(UV.x, 1.0 - UV.x, mirrored), UV.y);
	vec4 cloud = texture(atlas, (clamp(at, 0.004, 0.996) + cell) * 0.5);
	vec3 color = mix(shade.rgb, body.rgb, smoothstep(0.05, 0.45, cloud.r));
	color = mix(color, lit.rgb, smoothstep(0.42, 0.85, cloud.r));
	color = mix(color, vec3(1.0, 0.93, 0.76), cloud.g * backlight);
	color = mix(color, air.rgb, clamp(haze + (1.0 - cloud.b) * 0.35, 0.0, 0.9));
	color = mix(color, color * (0.55 + regime_color.rgb * 0.75), regime_strength * 0.5);
	ALBEDO = color;
	ALPHA = cloud.a * (1.0 - haze * 0.4);
}
