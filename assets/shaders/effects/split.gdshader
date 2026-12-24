shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// A crack that tears open in the ground with light inside. UV.x runs from side to side, UV.y
// from where it began to its end. NORMAL points to the side where UV.x is 1, and COLOR.r is half
// the width, in metres.
//
// With a [chasm] one looks down into it: the line of sight is followed to one of the walls or to
// what glows at the bottom, which therefore moves against the rim when the camera does.

uniform vec4 color : source_color = vec4(1.0);
uniform vec4 deep : source_color = vec4(0.2, 0.08, 0.03, 1.0);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float opened = 0.0; // how far it has torn
uniform float fading = 0.0;
uniform float chasm = 0.0; // how deep it is, in metres. 0 is a flat drawing.

const float LEANING = 0.25; // how much closer the walls are at the bottom, as a share of the width
const float UNLIT = 0.10; // of the way down, where the stone is dark and unlit
const float STEEP = 0.34; // the line of sight falls at least like this, or a crack far away would show nothing but its rim
const vec3 HOT = vec3(1.7, 1.5, 1.05);

varying vec3 aside;
varying vec3 spot;
varying float half_width;

void vertex() {
	aside = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
	spot = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	half_width = COLOR.r;
}

// What one sees inside. [at] is the place between the walls, from -1 to 1, and [room] half the
// distance between them, in metres.
vec3 look_into(float at, float room, vec3 sight, vec2 place) {
	float bottom = chasm * smoothstep(0.0, 0.16, room);
	float slope = max(-sight.y, STEEP);
	float drift = dot(sight, normalize(aside)) / slope; // metres to the side for each metre down
	float lean = room * LEANING / max(bottom, 0.01);
	float x = at * room;
	float right = (room - x) / max(drift + lean, 0.0001);
	float left = (room + x) / max(lean - drift, 0.0001);
	float down = min(bottom, min(right, left));
	float low = down / max(bottom, 0.01);
	vec2 seen = place + sight.xz / slope * down;

	float rock = texture(noise, vec2(seen.x + seen.y, down * 1.6) * 0.55).r;
	vec3 wall = mix(deep.rgb * 0.22, color.rgb * 0.95, smoothstep(UNLIT, 0.70, low + (rock - 0.5) * 0.35));
	// The melt creeps along, with a darker crust drifting on it.
	float crust = texture(noise, seen * 0.42 + vec2(TIME * 0.05, TIME * 0.03)).a;
	float swirl = texture(noise, seen * 0.9 - vec2(TIME * 0.09, 0.0)).r;
	vec3 melt = mix(color.rgb * 1.1, HOT, smoothstep(0.40, 0.70, swirl * 0.6 + crust * 0.5));
	melt = mix(melt, deep.rgb, smoothstep(0.62, 0.78, crust) * 0.55);
	return mix(wall, melt, smoothstep(0.86, 0.99, low));
}

void fragment() {
	float side = UV.x * 2.0 - 1.0;
	float across = abs(side);
	float ragged = texture(noise, UV2 * 0.4).a * 0.45;
	float wide = smoothstep(0.0, 0.25, opened * 1.2 - UV.y) * (1.0 - fading * 0.6);
	float share = wide * (1.0 - ragged);
	float depth = share - across; // above 0 it is open
	float glow = smoothstep(0.10, 0.45, depth) * (1.0 - fading);
	vec3 light = mix(color.rgb, vec3(1.6, 1.5, 1.2), smoothstep(0.5, 0.75, depth));
	vec3 flat_look = mix(deep.rgb * 0.35, light, glow);
	if (chasm > 0.0) {
		vec3 sight = normalize(spot - CAMERA_POSITION_WORLD);
		vec3 inside = look_into(side / max(share, 0.001), share * half_width, sight, spot.xz);
		vec3 cold = deep.rgb * 0.12;
		ALBEDO = mix(inside, cold, max(fading, smoothstep(0.05, 0.015, depth) * 0.85));
	} else {
		ALBEDO = flat_look;
	}
	ALPHA = smoothstep(0.0, 0.04, depth) * (1.0 - smoothstep(0.5, 1.0, fading));
}
