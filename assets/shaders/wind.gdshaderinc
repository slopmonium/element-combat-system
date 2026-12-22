// The breeze over the island. src/visuals/wind/wind.gd has the same gusts for scripts.

const vec3 WIND_TOWARD = vec3(0.87, 0.0, 0.49);
const float GUST_SPEED = 7.0;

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
	return WIND_TOWARD * (gust + shiver * gust) + vec3(-WIND_TOWARD.z, 0.0, WIND_TOWARD.x) * shiver;
}
