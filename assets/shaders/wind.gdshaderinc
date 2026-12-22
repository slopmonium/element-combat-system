// The breeze over the island. src/visuals/wind/wind.gd has the same gusts for scripts.

const vec3 WIND_TOWARD = vec3(0.87, 0.0, 0.49);
const float GUST_SPEED = 7.0;

// Where time stands still, so does the air, in the middle of a gust that spread from here.
// w is 1 while it holds.
global uniform vec4 held_gust;
// So near to the lamp the air moves even then.
global uniform vec4 lamp_circle;

// 1 where the air moves, 0 where it is held.
float wind_life(vec3 place) {
	float near_lamp = step(0.1, lamp_circle.w) * smoothstep(lamp_circle.w + 0.8, lamp_circle.w - 0.6, distance(place, lamp_circle.xyz));
	return max(1.0 - held_gust.w, near_lamp);
}

// The held gust, in rings around where it came from.
vec3 wind_held(vec3 place) {
	vec2 out_from = place.xz - held_gust.xz;
	float away = length(out_from) + 0.01;
	float ring = 1.15 + 0.45 * sin(away * 0.46 + sin(out_from.x * 0.13) * 0.9 + sin(out_from.y * 0.17) * 0.9);
	return vec3(out_from.x, 0.0, out_from.y) / away * ring;
}

// About 1 in an ordinary gust, 0.15 in a lull.
float wind_gust(vec3 place, float seconds) {
	float along = dot(place, WIND_TOWARD) - seconds * GUST_SPEED;
	float across = dot(place, vec3(-WIND_TOWARD.z, 0.0, WIND_TOWARD.x));
	return 0.6 + 0.35 * sin(along * 0.11 + sin(across * 0.09) * 1.4) + 0.22 * sin(along * 0.29 + across * 0.13) + 0.10 * sin(along * 0.83 - across * 0.31);
}

// Which way something rooted leans, in metres for each metre it gives way.
vec3 wind_lean(vec3 place, float seconds) {
	float gust = wind_gust(place, seconds);
	float shiver = sin(seconds * 2.3 + dot(place, vec3(0.9, 0.7, 1.1))) * 0.16;
	vec3 moving = WIND_TOWARD * (gust + shiver * gust) + vec3(-WIND_TOWARD.z, 0.0, WIND_TOWARD.x) * shiver;
	return mix(wind_held(place), moving, wind_life(place));
}
