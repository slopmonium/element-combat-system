shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// What streams along a hose. UV.y runs from its source outward, UV.x around it.

uniform vec4 color : source_color = vec4(1.0);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float shift = 0.0; // so that two of them do not look the same
uniform float ragged = 0.3; // how much its far end is torn into tongues. At 0 it ends evenly, where it stops striking
uniform float grown = 1.0; // how far it reaches already
uniform float left = 1.0; // how much of it is still there

void vertex() {
	float swell = sin(UV.x * TAU * 3.0 + UV.y * 9.0 - TIME * 22.0 + shift * TAU);
	VERTEX.xy *= 1.0 + min(ragged * 0.3, 0.09) * swell * UV.y;
	VERTEX *= grown;
}

void fragment() {
	// Clouds and streaks that roll outward and turn a little. Whole numbers around it leave no seam.
	float turned = UV.x + UV.y * 0.18 + shift;
	float clouds = texture(noise, vec2(turned, UV.y * 0.5 - TIME * 0.9)).r;
	float streaks = texture(noise, vec2(turned, UV.y * 0.34 - TIME * 1.2)).b;
	float strong = clouds * 0.62 + streaks * 0.38;
	float body = strong + 0.24 - UV.y * mix(UV.y, 1.0, ragged) * ragged - (1.0 - left) * 0.6;
	vec3 deep = color.rgb * vec3(0.52, 0.42, 0.52);
	ALBEDO = mix(deep, color.rgb * 1.1, smoothstep(0.46, 0.56, body));
	ALBEDO = mix(ALBEDO, mix(color.rgb, vec3(1.0), 0.45) * 1.25, smoothstep(0.78, 0.88, body));
	ALPHA = smoothstep(0.38, 0.46, body) * smoothstep(1.0, mix(0.97, 0.86, min(ragged * 4.0, 1.0)), UV.y) * color.a * 0.9;
}
