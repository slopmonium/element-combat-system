shader_type spatial;
render_mode unshaded, cull_back, depth_draw_always, shadows_disabled, fog_disabled;
// Light that has taken a shape: a pillar, a blade, a quill. Dark at its edges, so that it
// stands out against a bright world. COLOR.r is how bright a part is, COLOR.g how much it is
// grooved.

uniform vec4 color : source_color = vec4(1.0);
uniform vec4 deep : source_color = vec4(0.3, 0.1, 0.0, 1.0);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float tall = 1.0;
// From 0 to 1: how far it has formed from its foot up, how bright it flares, and how much of
// it has crumbled, from the top down.
uniform float formed = 1.0;
uniform float flare = 0.0;
uniform float gone = 0.0;

varying vec3 spot;

void vertex() {
	spot = VERTEX;
}

void fragment() {
	float up = clamp(spot.y / tall, 0.0, 1.0);
	float around = atan(spot.x, spot.z) / TAU;
	float grain = texture(noise, vec2(spot.x + spot.z, spot.y) * 0.21).r;
	float left = formed * 1.2 - up - grain * 0.2; // below 0 it is not there yet
	float crumbling = up * 0.55 + (1.0 - grain) * 0.75 - (1.0 - gone) * 1.35; // above 0 it is gone
	if (left < 0.0 || crumbling > 0.0) {
		discard;
	}
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float streaks = texture(noise, vec2(around * 3.0, up * 0.22 - TIME * 0.35)).b;
	float groove = smoothstep(0.30, 0.42, abs(fract(around * 14.0) - 0.5)) * COLOR.g;
	vec3 paint = mix(deep.rgb, color.rgb, clamp(COLOR.r * (0.45 + facing * 0.65) - groove * 0.45 + (streaks - 0.5) * 0.28, 0.0, 1.0));
	paint = mix(paint, color.rgb * 1.35 + 0.18, smoothstep(0.66, 0.74, streaks) * 0.55);
	paint = mix(paint, color.rgb * 1.5 + 0.22, flare * (0.25 + 0.75 * facing));
	paint = mix(paint, deep.rgb * 0.4, smoothstep(0.34, 0.20, facing) * (1.0 - flare * 0.6)); // the ink at its edge
	float ember = max(smoothstep(0.07, 0.0, left) * step(formed, 0.999), smoothstep(-0.09, 0.0, crumbling) * step(0.001, gone));
	ALBEDO = mix(paint, vec3(1.8, 1.65, 1.3), ember);
}
