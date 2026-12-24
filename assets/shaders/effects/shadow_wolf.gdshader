shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// A wolf made of shadow that stands, walks and bounds. A vertex colour says what a part is: red is an eye,
// green a leg (half for the front, whole for the hind ones), blue how late that leg is as a share of
// a bound, and alpha how close it is to a loose end of the fur.

uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
// How many rounds its legs have made.
uniform float rounds = 0.0;
// From a walk, 0, to a full run, 1. And how much its legs move at all: not when it stands.
uniform float haste = 1.0;
uniform float stir = 1.0;
// From 0, a wisp of smoke, to 1, a wolf. And how far it is drawn out behind itself, in metres.
uniform float formed = 1.0;
uniform float drawn_out = 0.0;
uniform vec4 shade : source_color = vec4(0.012, 0.006, 0.014, 1.0);
uniform vec4 rim : source_color = vec4(0.95, 0.20, 0.10, 1.0);
uniform vec4 glow : source_color = vec4(1.0, 0.86, 0.08, 1.0);

// Where the legs turn: height, and how far back for the front and the hind ones.
const float HIP = 0.66;
const float FRONT = -0.38;
const float HIND = 0.44;
const float KNEE = 0.40;
// Metres from the lens.
const float NEAREST = 1.3;
const float CLOSE = 2.7;

varying vec3 at;
varying vec4 part;

vec2 turned(vec2 place, vec2 about, float angle) {
	vec2 arm = place - about;
	return about + vec2(arm.x * cos(angle) - arm.y * sin(angle), arm.x * sin(angle) + arm.y * cos(angle));
}

void vertex() {
	at = VERTEX;
	part = COLOR;
	float beat = rounds * TAU;
	if (part.g > 0.25) {
		bool hind = part.g > 0.75;
		// In a bound the front and the hind legs take turns. At a walk one leg after another steps.
		float bounding = part.b + (hind ? 0.5 : 0.0);
		float walking = (VERTEX.x > 0.0 ? 0.5 : 0.0) + (hind ? 0.22 : 0.0);
		vec2 round_of = mix(vec2(sin(beat - walking * TAU), cos(beat - walking * TAU)) * 0.42, vec2(sin(beat - bounding * TAU), cos(beat - bounding * TAU)), haste) * stir;
		float swing = round_of.x;
		// The shin folds while the leg comes forward.
		float fold = max(round_of.y, 0.0) * (hind ? 1.1 : -1.3);
		if (VERTEX.y < KNEE) {
			VERTEX.yz = turned(VERTEX.yz, vec2(KNEE, hind ? 0.36 : -0.31), fold);
		}
		VERTEX.yz = turned(VERTEX.yz, vec2(HIP, hind ? HIND : FRONT), swing * (hind ? 0.85 : 0.95));
	}
	// The back bends and stretches with every bound.
	float along = VERTEX.z;
	VERTEX.y += 0.17 * sin(beat) * (0.22 - along * along) * haste;
	VERTEX.z *= 1.0 + 0.07 * cos(beat) * haste;
	// Whoever does not run carries its head low, and its tail lower.
	float idle = 1.0 - haste;
	VERTEX.y -= idle * (0.34 * max(-along - 0.45, 0.0) + 0.42 * max(along - 0.62, 0.0));
	VERTEX.y += idle * 0.012 * sin(TIME * 2.6) * smoothstep(0.45, 0.70, at.y);
	// Loose ends lag behind, and smoke is drawn out far.
	float flutter = sin(beat * 2.0 + TIME * 3.0 + at.z * 9.0 + at.x * 14.0);
	VERTEX.yx += vec2(0.035, 0.02) * flutter * part.a;
	VERTEX.z += drawn_out * (0.35 + part.a) * (at.z + 1.2);
	VERTEX.xy = mix(vec2(0.0, 0.62), VERTEX.xy, mix(0.35, 1.0, formed));
}

void fragment() {
	float drift = rounds * 0.8 + TIME * 0.25;
	float cloud = texture(noise, vec2(at.z * 0.55 - drift * 0.35, at.y * 0.8 + at.x * 0.6)).b * 0.6 + texture(noise, vec2(at.z * 1.6 - drift * 0.9, at.y * 1.9 - at.x)).b * 0.4;
	// Whoever comes too close to the lens is smoke again.
	float whole = formed * mix(0.25, 1.0, smoothstep(NEAREST, CLOSE, length(VERTEX)));
	float body = cloud + whole * 1.25 - 0.62 - part.a * 0.42;
	if (body < 0.0 && part.r < 0.5) {
		discard;
	}
	// A thin light along its edge tells one wolf from the next. Loose fur has none.
	float edge = smoothstep(0.62, 0.92, 1.0 - abs(dot(normalize(NORMAL), VIEW))) * (1.0 - part.a);
	float lit = clamp(edge * 0.75 + smoothstep(0.10, 0.0, body) * 0.7 * (1.0 - whole), 0.0, 1.0);
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	lit = pow(lit, 2.2); // colours mix brighter there
#endif
	ALBEDO = mix(shade.rgb, rim.rgb, lit);
	if (part.r > 0.5) {
		ALBEDO = glow.rgb * step(0.3, formed);
	}
}
