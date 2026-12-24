shader_type canvas_item;
render_mode unshaded;
// Turns the picture into night with one lantern in it. Every point of the picture is seen
// along a line from the lens: where that meets the ground says how much light falls there, and
// how close it passes the lantern says how much of its glow hangs in the air before it.

uniform sampler2D picture : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D noise : repeat_enable, filter_linear;
// The figure that holds the lantern, wherever this is not clear.
uniform sampler2D kept : hint_default_transparent, repeat_disable, filter_linear;

uniform vec3 eye;
uniform vec3 rightward = vec3(1.0, 0.0, 0.0);
uniform vec3 upward = vec3(0.0, 1.0, 0.0);
uniform vec3 onward = vec3(0.0, 0.0, -1.0);

uniform vec3 lantern;
// How far its light reaches, in metres, and the height of the ground.
uniform float glow = 1.0;
uniform float ground = 0.0;
// From 0 to 1: how dark it is.
uniform float dark = 0.0;
// Where the wave of light began, and how many metres it has come. It leaves the day behind it.
uniform vec3 middle;
uniform float wave = 0.0;
uniform vec4 night : source_color = vec4(0.13, 0.17, 0.42, 1.0);
uniform vec4 warmth : source_color = vec4(1.0, 0.66, 0.30, 1.0);

const float FAR = 60.0;
// Waves that follow the first, metres between them, and how strong each is against the last.
const int WAVES = 3;
const float BETWEEN = 5.2;
const float WEAKER = 0.62;

void fragment() {
	vec3 seen = texture(picture, SCREEN_UV).rgb;
	vec2 at = vec2(SCREEN_UV.x, 1.0 - SCREEN_UV.y) * 2.0 - 1.0;
	vec3 way = normalize(onward + rightward * at.x + upward * at.y);

	float down = way.y < -0.002 && eye.y > ground ? (ground - eye.y) / way.y : FAR;
	vec3 floor_spot = eye + way * min(down, FAR);
	float lit_floor = glow / (glow + 0.9 * distance(floor_spot, lantern) * distance(floor_spot, lantern));
	float passing = max(dot(lantern - eye, way), 0.0);
	float beside = distance(eye + way * passing, lantern);
	float halo = exp(-beside * beside * 5.0 / glow) * 0.55 + exp(-beside * 2.6 / sqrt(glow)) * 0.30;
	float figure = smoothstep(0.25, 0.75, texture(kept, SCREEN_UV).a);
	float lit = mix(lit_floor, 0.20 + 0.10 * glow + 0.9 * exp(-beside * 2.4 / sqrt(glow)), figure);

	lit = max(lit, exp(-beside * beside * 40.0)); // the flame itself

	float bright = dot(seen, vec3(0.30, 0.55, 0.15));
	vec3 dim = mix(vec3(bright), seen, 0.35) * night.rgb * (0.55 + 0.45 * bright);
	vec3 warm = seen * mix(vec3(1.0), warmth.rgb * 1.25, 0.55 - 0.25 * figure);
	vec3 shown = mix(dim, warm, clamp(lit, 0.0, 1.0)) + warmth.rgb * halo * (0.55 - 0.40 * figure);

	// The wave rolls over the ground. What stands or hangs above the horizon it reaches last.
	float rough = texture(noise, floor_spot.xz * 0.06).r - 0.5;
	float away = distance(floor_spot.xz, middle.xz) + rough * 1.6;
	float behind = wave - min(away, 22.0);
	float over = smoothstep(0.0, 1.4 + wave * 0.12, behind) * step(0.001, wave);
	float crest = 0.0;
	for (int swell = 0; swell < WAVES; swell++) {
		float past = behind - float(swell) * BETWEEN;
		crest += smoothstep(-0.9, 0.0, past) * smoothstep(1.4 + wave * 0.10, 0.0, past) * pow(WEAKER, float(swell)) * step(float(swell) * BETWEEN, wave);
	}
	crest = min(crest, 1.0) * step(0.001, wave) * (1.0 - figure);
	shown = mix(shown, mix(seen, warm + warmth.rgb * 0.06, 0.6), over);
	shown = mix(shown, warmth.rgb * (0.75 + 0.5 * bright) + 0.10, crest * 0.62);
	COLOR = vec4(mix(seen, shown, dark), 1.0);
}
