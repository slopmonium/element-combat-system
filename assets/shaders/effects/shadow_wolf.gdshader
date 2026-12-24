shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// A wolf made of shadow that runs by itself. A vertex colour says what a part is: red is an eye,
// green a leg (half for the front, whole for the hind ones), blue how late that leg is as a share of
// a bound, and alpha how close it is to a loose end of the fur.

uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
// How many bounds it has run.
uniform float bounds = 0.0;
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

varying vec3 at;
varying vec4 part;

vec2 turned(vec2 place, vec2 about, float angle) {
	vec2 arm = place - about;
	return about + vec2(arm.x * cos(angle) - arm.y * sin(angle), arm.x * sin(angle) + arm.y * cos(angle));
}

void vertex() {
	at = VERTEX;
	part = COLOR;
	float beat = bounds * TAU;
	if (part.g > 0.25) {
		bool hind = part.g > 0.75;
		float swing = sin(beat - part.b * TAU + (hind ? PI : 0.0));
		float ahead = cos(beat - part.b * TAU + (hind ? PI : 0.0));
		// The shin folds while the leg comes forward.
		float fold = max(ahead, 0.0) * (hind ? 1.1 : -1.3);
		if (VERTEX.y < KNEE) {
			VERTEX.yz = turned(VERTEX.yz, vec2(KNEE, hind ? 0.36 : -0.31), fold);
		}
		VERTEX.yz = turned(VERTEX.yz, vec2(HIP, hind ? HIND : FRONT), swing * (hind ? 0.85 : 0.95));
	}
	// The back bends and stretches with every bound.
	float along = VERTEX.z;
	VERTEX.y += 0.17 * sin(beat) * (0.22 - along * along);
	VERTEX.z *= 1.0 + 0.07 * cos(beat);
	// Loose ends lag behind, and smoke is drawn out far.
	float flutter = sin(beat * 2.0 + at.z * 9.0 + at.x * 14.0);
	VERTEX.yx += vec2(0.035, 0.02) * flutter * part.a;
	VERTEX.z += drawn_out * (0.35 + part.a) * (at.z + 1.2);
	VERTEX.xy = mix(vec2(0.0, 0.62), VERTEX.xy, mix(0.35, 1.0, formed));
}

void fragment() {
	float cloud = texture(noise, vec2(at.z * 0.55 - bounds * 0.35, at.y * 0.8 + at.x * 0.6)).b * 0.6 + texture(noise, vec2(at.z * 1.6 - bounds * 0.9, at.y * 1.9 - at.x)).b * 0.4;
	float body = cloud + formed * 1.25 - 0.62 - part.a * 0.42;
	if (body < 0.0 && part.r < 0.5) {
		discard;
	}
	// A thin light along its edge tells one wolf from the next. Loose fur has none.
	float edge = smoothstep(0.62, 0.92, 1.0 - abs(dot(normalize(NORMAL), VIEW))) * (1.0 - part.a);
	ALBEDO = mix(shade.rgb, rim.rgb, clamp(edge * 0.75 + smoothstep(0.10, 0.0, body) * 0.7 * (1.0 - formed), 0.0, 1.0));
	if (part.r > 0.5) {
		ALBEDO = glow.rgb * step(0.3, formed);
	}
}
