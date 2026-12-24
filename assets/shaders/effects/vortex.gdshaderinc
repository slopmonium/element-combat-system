// How everything goes round in a whirlwind. Whirlwind has the same settings for all of its parts.

// Seconds that it has turned.
uniform float flow = 0.0;
// How much of its height it has, from 0 to 1, and how far it has burst apart.
uniform float grown = 1.0;
uniform float burst = 0.0;
// In metres: how high it stands, and how far from its middle the air turns at its foot and its crown.
uniform float tall = 9.0;
uniform float foot = 0.8;
uniform float crown = 3.4;

// Radians in a second, the way he turns who rides it: to the left.
const float SPIN = 7.5;

// The place at a share of its height, so many radians around, and so many times as far out as usual.
vec3 in_vortex(float high, float around, float out_from) {
	// A young one is slim: how wide it is depends on how high up it is, not on its share.
	float away = mix(foot, crown, pow(clamp(high, 0.0, 1.0) * grown, 1.35)) * out_from;
	away += burst * (4.0 + 5.0 * out_from);
	vec2 bent = vec2(sin(high * 4.0 + flow * 2.1), cos(high * 3.3 + flow * 1.7)) * 0.42 * high * (1.0 - burst);
	return vec3(bent.x - sin(around) * away, high * tall * grown * mix(1.0, 0.16, burst), bent.y - cos(around) * away);
}
