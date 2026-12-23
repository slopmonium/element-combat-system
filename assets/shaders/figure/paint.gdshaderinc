// The paint of figures, the same in both renderers. Compatibility takes ALBEDO, EMISSION and the
// colours of a material for sRGB. What painted() has decoded is therefore decoded once more there,
// which makes it deeper and darker, and that is how figures are meant to look. Forward+ expects
// linear colours and has to be asked for it. Work with chosen() colours, and hand over deepened() ones.

#include "res://assets/shaders/toon.gdshaderinc"

// A colour of the material as it was chosen, before anything decoded it.
vec3 chosen(vec3 color) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	return color;
#else
	return mix(1.055 * pow(color, vec3(1.0 / 2.4)) - 0.055, color * 12.92, lessThan(color, vec3(0.0031308)));
#endif
}

// For ALBEDO and EMISSION.
vec3 deepened(vec3 color) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	return color;
#else
	return painted(color);
#endif
}
