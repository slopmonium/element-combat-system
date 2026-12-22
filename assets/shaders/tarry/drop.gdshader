shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never, blend_add, cull_disabled, fog_disabled;
// Rain that hangs in the air, and embers that never went out. Rain fills a box around the
// camera, which every drop leaves on one side to come back on the other. It makes way for
// whoever walks, and falls wherever the lamp is near. INSTANCE_CUSTOM.r is a random number.

global uniform vec4 lamp_circle;
global uniform vec4 walker;

uniform vec4 color : source_color = vec4(0.72, 0.78, 1.0, 1.0);
uniform vec4 lit : source_color = vec4(1.0, 0.86, 0.60, 1.0);
uniform vec3 star = vec3(0.0, 60.0, -44.0);
uniform vec3 box = vec3(0.0); // none: drops stay where they are
uniform float size = 0.02;
uniform float stretch = 7.0;
uniform float strength = 0.6;
uniform float falling = 0.0; // 1 once it rains again
uniform vec4 dry[3]; // roofs one can stand under: least and most in x and z
uniform vec2 dry_height[3];

varying float shown;
varying vec3 tone;

const float SPEED = 7.0;

void vertex() {
	vec3 at = MODEL_MATRIX[3].xyz;
	float chance = INSTANCE_CUSTOM.r;
	bool is_rain = box.x > 0.0;
	if (is_rain) {
		vec3 middle = CAMERA_POSITION_WORLD - INV_VIEW_MATRIX[2].xyz * box.x * 0.36;
		at.y -= falling * TIME * SPEED * (0.8 + 0.4 * chance);
		at = middle + (fract((at - middle) / box + 0.5) - 0.5) * box;
	}
	float in_circle = step(0.1, lamp_circle.w) * smoothstep(lamp_circle.w + 0.8, lamp_circle.w - 0.6, distance(at, lamp_circle.xyz));
	if (is_rain) {
		// A few metres of fall, over and over.
		at.y -= in_circle * (fract(TIME * (1.4 + chance) + chance * 9.0) - 0.5) * 1.6;
	} else {
		at.y += in_circle * fract(TIME * 0.3 + chance) * 0.8;
	}
	vec3 body = at - walker.xyz;
	body.y = max(abs(body.y) - 0.7, 0.0) * 1.3;
	float near = length(body);
	vec2 aside = normalize(at.xz - walker.xz + vec2(0.001));
	at.xz += aside * smoothstep(1.25, 0.2, near) * 0.7;

	vec3 toward = CAMERA_POSITION_WORLD - at;
	float away = length(toward);
	toward /= away;
	vec3 up = is_rain ? vec3(0.0, 1.0, 0.0) : INV_VIEW_MATRIX[1].xyz;
	vec3 side = normalize(cross(up, toward));
	float wide = size * (0.7 + 0.6 * chance) * max(1.0, away * 0.055);
	VERTEX = (inverse(MODEL_MATRIX) * vec4(at + side * VERTEX.x * wide + up * VERTEX.y * wide * stretch * (1.0 + max(falling, in_circle) * 3.0), 1.0)).xyz;

	shown = strength * smoothstep(0.5, 1.4, away);
	if (is_rain) {
		shown *= smoothstep(box.x * 0.5, box.x * 0.30, length((at - CAMERA_POSITION_WORLD) * vec3(0.72, 0.9, 0.72)));
		shown *= step(0.02, at.y);
		for (int i = 0; i < 3; i++) {
			bool inside = at.x > dry[i].x && at.x < dry[i].y && at.z > dry[i].z && at.z < dry[i].w && at.y > dry_height[i].x && at.y < dry_height[i].y;
			shown *= inside ? 0.0 : 1.0;
		}
	}
	// Drops between the eye and the star catch its light.
	float through = pow(max(dot(-toward, normalize(star - at)), 0.0), 6.0);
	tone = mix(color.rgb, lit.rgb, is_rain ? 0.25 + 0.75 * through : 1.0) * (0.55 + 1.3 * through + 0.25 * chance);
}

void fragment() {
	vec2 at = UV * 2.0 - 1.0;
	float shape = smoothstep(1.0, 0.25, length(at));
	float glint = smoothstep(0.45, 0.0, length(at - vec2(-0.2, -0.35)));
	ALBEDO = tone * (0.6 + glint);
	ALPHA = shape * shown;
}
