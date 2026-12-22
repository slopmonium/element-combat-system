// Cel shading shared by the world and the characters: two tones with a soft edge. Shade is
// a cool violet, never just darker.

const vec3 SHADE = vec3(0.52, 0.47, 0.68);

vec3 toon(float facing, float shadow, float edge, float softness, vec3 light_color) {
	float lit = smoothstep(edge - softness, edge + softness, facing) * smoothstep(0.15, 0.65, shadow);
	return light_color / PI * mix(SHADE, vec3(1.0), lit);
}

// Vertex colours are painted in sRGB.
vec3 painted(vec3 color) {
	return mix(pow((color + 0.055) / 1.055, vec3(2.4)), color / 12.92, lessThan(color, vec3(0.04045)));
}
