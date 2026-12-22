shader_type canvas_item;
// Arcane UI's faint two-layer starfield, over a dimmed arena.

float dots(vec2 at, float spacing, vec2 offset) {
	vec2 cell = mod(at - offset, spacing) - spacing * 0.5;
	return 1.0 - smoothstep(0.6, 1.5, length(cell));
}

void fragment() {
	vec2 at = UV / fwidth(UV);
	vec3 parchment = vec3(0.925, 0.902, 0.855);
	vec3 gold = vec3(0.839, 0.682, 0.361);
	float small = dots(at, 48.0, vec2(0.0)) * 0.22;
	float large = dots(at, 97.0, vec2(23.0, 41.0)) * 0.3;
	COLOR = vec4(COLOR.rgb + parchment * small + gold * large, COLOR.a);
}
