// Cel shading shared by the world and the characters: two tones with a soft edge. Shade is
// a cool violet, never just darker.

const vec3 SHADE = vec3(0.52, 0.47, 0.68);

// How much of the shade is painted on. Real bounced light needs room to show.
global uniform float shade_fill;

// Where the sun hangs when it is so near that its light fans out, and w is 1 then.
global uniform vec4 near_sun;

// The way to the sun from a point, both as the camera sees them. Shadows still fall the way
// of the light itself, which follows the camera.
vec3 sunward(vec3 light, vec3 seen_at, mat4 view) {
	vec3 way = (view * vec4(near_sun.xyz, 1.0)).xyz - seen_at;
	return near_sun.w > 0.5 ? normalize(way) : light;
}

vec3 toon(float facing, float shadow, float edge, float softness, vec3 light_color) {
	float lit = smoothstep(edge - softness, edge + softness, facing) * smoothstep(0.15, 0.65, shadow);
	return light_color / PI * mix(SHADE * shade_fill, vec3(1.0), lit);
}

// Relief changes a lit surface too little for two tones to show it. This brightens what
// leans into the light and dims what leans away.
float modelled(float facing, float amount) {
	return mix(1.0, 0.72 + 0.4 * smoothstep(0.45, 0.95, facing), amount);
}

// Shine on metal and wet stone, as one clear patch.
float gleam(vec3 normal, vec3 light, vec3 view, float roughness) {
	float sharp = mix(260.0, 12.0, roughness);
	float shine = pow(clamp(dot(normal, normalize(light + view)), 0.0, 1.0), sharp);
	return smoothstep(0.35, 0.65, shine);
}

// Light from a lamp or a spell, which fades with distance and leaves the shade alone.
vec3 lamp(float facing, float reach, vec3 light_color) {
	return light_color / PI * reach * smoothstep(0.3, 0.75, facing);
}

// What to multiply a material's colour by, so that a tint does the same in both renderers:
// Compatibility multiplies colours that are still in sRGB.
vec3 tinting(vec3 color) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	return color;
#else
	return mix(pow((color + 0.055) / 1.055, vec3(2.4)), color / 12.92, lessThan(color, vec3(0.04045)));
#endif
}

// Vertex colours are painted in sRGB.
vec3 painted(vec3 color) {
	return mix(pow((color + 0.055) / 1.055, vec3(2.4)), color / 12.92, lessThan(color, vec3(0.04045)));
}
