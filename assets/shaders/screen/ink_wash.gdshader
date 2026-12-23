shader_type canvas_item;
render_mode unshaded;
// Turns the picture into dark ink on warm paper. What is as violet as the ink of the archive
// keeps its colour. Seven looks at pictures, so that phones manage.

uniform sampler2D picture : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D noise : repeat_enable, filter_linear;
// What the paper leaves as it is, wherever this is not clear.
uniform sampler2D kept : hint_default_transparent, repeat_disable, filter_linear;
// How far the paper has spread from the middle, from 0 to 1, and how far the colours have
// come back after it.
uniform float spread = 0.0;
uniform float cleared = 0.0;
// Light ink on dark paper, from 0 to 1.
uniform float negative = 0.0;
uniform vec4 paper : source_color = vec4(0.93, 0.86, 0.73, 1.0);
uniform vec4 ink : source_color = vec4(0.08, 0.05, 0.11, 1.0);

float brightness(vec3 seen) {
	return dot(seen, vec3(0.30, 0.55, 0.15));
}

void fragment() {
	vec2 at = SCREEN_UV;
	float shape = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 sheet = vec2(at.x * shape, at.y);
	vec3 seen = texture(picture, at).rgb;
	vec4 fibre = texture(noise, sheet * 0.9);
	vec4 blots = texture(noise, sheet * 0.33 + 0.4);

	// Lines, where light and dark meet.
	vec2 near = vec2(1.0 / shape, 1.0) * 0.0022;
	float slant = brightness(texture(picture, at + near).rgb) - brightness(texture(picture, at - near).rgb);
	float other = brightness(texture(picture, at + near * vec2(1.0, -1.0)).rgb) - brightness(texture(picture, at + near * vec2(-1.0, 1.0)).rgb);
	float line = smoothstep(0.10, 0.30, abs(slant) + abs(other));

	// Three washes of ink that pool at their edges.
	float shade = brightness(seen) + (blots.r - 0.5) * 0.10 + (fibre.b - 0.5) * 0.07;
	float tone = 0.34 * smoothstep(0.60, 0.53, shade) + 0.33 * smoothstep(0.40, 0.33, shade) + 0.30 * smoothstep(0.20, 0.13, shade);
	tone = max(tone, line * 0.85);
	vec2 off = (at - 0.5) * 2.0;
	tone = max(tone, smoothstep(0.62, 1.25, length(off * vec2(0.85, 1.0)) + (blots.r - 0.5) * 0.9) * 0.92);
	vec3 drawn = mix(paper.rgb * (0.93 + 0.14 * fibre.a), ink.rgb, tone);

	drawn = mix(drawn, mix(paper.rgb, ink.rgb, 1.0 - smoothstep(0.25, 0.60, tone)), negative);

	// Violet stays: blue above red above green, and clearly so.
	float strongest = max(max(seen.r, seen.g), seen.b);
	float violet = smoothstep(0.30, 0.48, (seen.b - seen.g) / max(strongest, 0.05)) * smoothstep(0.02, 0.10, seen.r - seen.g) * smoothstep(-0.02, 0.10, seen.b - seen.r) * smoothstep(0.16, 0.32, seen.b);
	drawn = mix(drawn, seen, violet);

	// It soaks outward from the middle with a wet edge, and leaves the same way.
	float reach = length(off * vec2(shape, 1.0)) / length(vec2(shape, 1.0)) + (blots.r - 0.5) * 0.5;
	float soaked = spread * 1.5 - 0.15 - reach;
	float left = reach + 0.15 - cleared * 1.6;
	float covered = smoothstep(0.0, 0.05, soaked) * smoothstep(0.0, 0.05, left);
	drawn = mix(drawn, ink.rgb, smoothstep(0.14, 0.02, min(soaked, left)) * 0.8);
	covered *= 1.0 - smoothstep(0.25, 0.75, texture(kept, at).a);
	COLOR = vec4(mix(seen, drawn, covered), 1.0);
}
