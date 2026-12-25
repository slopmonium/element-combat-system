// Along which line each point of the finished picture is seen, and where that meets the ground.
// GroundWash fills these in.

uniform vec3 eye;
uniform vec3 rightward = vec3(1.0, 0.0, 0.0);
uniform vec3 upward = vec3(0.0, 1.0, 0.0);
uniform vec3 onward = vec3(0.0, 0.0, -1.0);
// The height of the ground.
uniform float ground = 0.0;

const float FAR = 60.0;

vec3 way_through(vec2 screen) {
	vec2 at = vec2(screen.x, 1.0 - screen.y) * 2.0 - 1.0;
	return normalize(onward + rightward * at.x + upward * at.y);
}

vec3 ground_along(vec3 way) {
	float down = way.y < -0.002 && eye.y > ground ? (ground - eye.y) / way.y : FAR;
	return eye + way * min(down, FAR);
}
