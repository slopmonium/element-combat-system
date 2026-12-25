shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Ground that is about to be struck: a fan around the middle, or a lane. It fills up from the
// attacker outward until the blow comes. The far end is at UV.y = 0.

uniform vec4 color : source_color = vec4(1.0);
uniform vec2 size = vec2(1.0); // metres
uniform float arc = 0.0; // radians of a fan, 0 is a lane
uniform float filled = 0.0;
uniform float strength = 1.0;

void fragment() {
	vec2 at = (UV - 0.5) * size; // metres
	float length_of = size.y;
	float out_there;
	float inside; // metres to the nearest edge
	if (arc > 0.0) {
		length_of = size.y * 0.5;
		out_there = length(at);
		float turn = abs(atan(at.x, -at.y));
		float aside = arc >= 6.28 ? length_of : sin(min(arc * 0.5 - turn, 1.5708)) * out_there;
		inside = min(length_of - out_there, aside);
	} else {
		out_there = size.y * 0.5 - at.y;
		inside = min(size.x * 0.5 - abs(at.x), size.y * 0.5 - abs(at.y));
	}
	float soft = max(fwidth(inside), 0.004);
	float there = smoothstep(0.0, soft, inside);
	float rim = 1.0 - smoothstep(0.07, 0.07 + soft, inside);
	float ink = smoothstep(0.07, 0.07 + soft, inside) * (1.0 - smoothstep(0.13, 0.13 + soft, inside));
	float front = filled * length_of;
	float full = step(out_there, front);
	float edge = smoothstep(0.5, 0.0, abs(front - out_there)) * full;
	// Chevrons run outward, so that one sees which way it comes.
	float way = arc > 0.0 ? out_there : out_there - abs(at.x) * 0.7;
	float chevron = smoothstep(0.42, 0.5, abs(fract(way * 0.45 - TIME * 1.1) - 0.5) + 0.06);
	ALBEDO = mix(color.rgb * (0.7 + 0.3 * full), color.rgb * 0.28, ink);
	ALBEDO = mix(ALBEDO, mix(color.rgb, vec3(1.0), 0.35) * 1.2, max(rim, edge * 0.7));
	float wash = 0.13 + 0.21 * full + 0.16 * chevron + 0.3 * edge;
	ALPHA = clamp(max(wash, max(rim * 0.95, ink * 0.55)), 0.0, 1.0) * there * strength * color.a;
}
