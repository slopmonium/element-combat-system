shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// A shock running out over the ground, torn at the back like a brush stroke.

uniform vec4 color : source_color = vec4(1.0);
uniform float progress = 0.0;
uniform float thickness = 0.16;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float away = length(p);
	float angle = atan(p.y, p.x) / TAU;
	float edge = 1.0 - pow(1.0 - progress, 3.0);
	float wide = thickness * (1.6 - progress);
	float depth = (away - edge + wide) / wide; // 0 at the back, 1 at the front
	float torn = texture(noise, vec2(angle * 6.0, away * 0.5 - progress * 0.4)).b;
	float band = step(depth, 1.0) * smoothstep(0.34, 0.62, torn * 0.75 + depth * 0.55 - progress * 0.18) * step(0.0, depth);
	float hot = smoothstep(0.72, 0.9, depth) * step(depth, 0.96);
	float wash = step(away, edge) * 0.13 * away;
	ALBEDO = mix(mix(color.rgb * 0.7, color.rgb * 1.3, depth), vec3(1.5), hot * (1.0 - progress));
	ALPHA = clamp(band + wash, 0.0, 1.0) * color.a * (1.0 - smoothstep(0.4, 1.0, progress)) * step(away, 1.0);
}
