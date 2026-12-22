// Relief and tone taken from scans, which tools/textures/surfaces.py repaints. The colour
// always stays the game's own.

global uniform float surface_detail;

struct Relief {
	vec3 lean; // how far the surface leans, along the axes it was asked for in
	float height; // dark in hollows, bright on ridges, a half is even
	float tone;
};

Relief relief_on_ground(vec4 texel) {
	vec2 lean = texel.rg * 2.0 - 1.0;
	return Relief(vec3(lean.x, 0.0, lean.y), texel.b, texel.a);
}

// From three sides at once, for shapes without texture coordinates.
Relief relief_around(sampler2D scan, vec3 at, vec3 facing) {
	vec3 share = pow(abs(facing), vec3(6.0));
	share /= share.x + share.y + share.z;
	vec4 from_x = texture(scan, vec2(at.z, -at.y));
	vec4 from_y = texture(scan, at.xz);
	vec4 from_z = texture(scan, vec2(at.x, -at.y));
	vec2 x = from_x.rg * 2.0 - 1.0;
	vec2 y = from_y.rg * 2.0 - 1.0;
	vec2 z = from_z.rg * 2.0 - 1.0;
	vec3 lean = vec3(0.0, -x.y, x.x) * share.x + vec3(y.x, 0.0, y.y) * share.y + vec3(z.x, -z.y, 0.0) * share.z;
	vec2 rest = from_x.ba * share.x + from_y.ba * share.y + from_z.ba * share.z;
	return Relief(lean, rest.x, rest.y);
}

// Hollows sink into the violet of the shade, and ridges catch the warm light.
vec3 weathered(vec3 color, Relief relief, float amount) {
	float hollow = smoothstep(0.42, 0.1, relief.height);
	float ridge = smoothstep(0.58, 0.9, relief.height);
	vec3 worn = color * (0.90 + 0.20 * relief.tone);
	worn = mix(worn, worn * vec3(0.66, 0.60, 0.78), hollow * 0.42);
	worn = mix(worn, worn * vec3(1.14, 1.10, 1.02), ridge * 0.5);
	return mix(color, worn, amount * 0.6);
}
