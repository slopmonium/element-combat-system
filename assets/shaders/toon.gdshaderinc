// Cel shading shared by the world and the characters: two tones with a soft edge. Shade is
// a cool violet, never just darker.

const vec3 SHADE = vec3(0.52, 0.47, 0.68);

// How much of the shade is painted on. Real bounced light needs room to show.
global uniform float shade_fill;

vec3 toon(float facing, float shadow, float edge, float softness, vec3 light_color) {
	float lit = smoothstep(edge - softness, edge + softness, facing) * smoothstep(0.15, 0.65, shadow);
	return light_color / PI * mix(SHADE * shade_fill, vec3(1.0), lit);
}

// Light from a lamp or a spell, which fades with distance and leaves the shade alone.
vec3 lamp(float facing, float reach, vec3 light_color) {
	return light_color / PI * reach * smoothstep(0.3, 0.75, facing);
}

// Vertex colours are painted in sRGB.
vec3 painted(vec3 color) {
	return mix(pow((color + 0.055) / 1.055, vec3(2.4)), color / 12.92, lessThan(color, vec3(0.04045)));
}
