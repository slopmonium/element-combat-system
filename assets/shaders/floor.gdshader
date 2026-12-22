shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
// The council floor: the ideology wheel laid in stone. The ruler's sector lights up,
// and its colour spreads across the rest.

uniform vec4 stone : source_color = vec4(0.35, 0.33, 0.38, 1.0);
uniform vec4 joint : source_color = vec4(0.17, 0.145, 0.19, 1.0);
uniform vec4 inlay : source_color = vec4(0.58, 0.49, 0.36, 1.0);
uniform vec3 sectors[6]; // linear
uniform int ruler = -1;
uniform float rule = 0.0; // 0 to 1, how established the ruler looks
uniform float apothem = 17.0;

varying vec3 world;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(41.3, 289.1))) * 4375.85);
}

float line(float value, float width) {
	float smoothing = fwidth(value) + 0.0001;
	return 1.0 - smoothstep(width, width + smoothing, abs(value));
}

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world.xz;
	float turn = fract(atan(p.x, -p.y) / TAU + 1.0 + 1.0 / 12.0); // Crown is -Z, clockwise
	int sector = int(floor(turn * 6.0)) % 6;
	float local = (fract(turn * 6.0) - 0.5) * TAU / 6.0;
	float ring_distance = length(p) * cos(local); // straight lines parallel to the walls
	float across = length(p) * sin(local);

	float course = ring_distance / 1.55;
	float row = floor(course);
	float stagger = mod(row, 2.0) * 0.5;
	vec2 tile = vec2(row, floor(across / 1.9 + stagger) + float(sector) * 37.0);
	float joints = max(line(abs(fract(course) - 0.5) - 0.5, 0.014), line(abs(fract(across / 1.9 + stagger) - 0.5) - 0.5, 0.012));

	vec3 tint = sectors[sector];
	vec3 base = stone.rgb * (0.86 + 0.24 * hash(tile));
	base = mix(base, base * (0.6 + tint * 1.3), 0.24);

	float is_ruler = (sector == ruler) ? 1.0 : 0.0;
	vec3 ruling = ruler >= 0 ? sectors[ruler] : vec3(0.0);
	base = mix(base, ruling * 0.45, rule * (is_ruler * 0.62 + 0.16));

	vec3 surface = mix(base, joint.rgb, joints * 0.8);
	float edge = apothem * 0.42;
	float inlays = max(line(ring_distance - edge, 0.07), line(ring_distance - edge - 0.32, 0.025));
	inlays = max(inlays, line(ring_distance - 2.4, 0.05));
	float spoke = length(p) * sin(TAU / 12.0 - abs(local));
	inlays = max(inlays, line(spoke, 0.045) * step(2.4, ring_distance) * step(ring_distance, edge));
	surface = mix(surface, inlay.rgb, inlays);
	ALBEDO = surface;
	EMISSION = ruling * rule * (inlays * 0.55 + is_ruler * 0.04);
	ROUGHNESS = 0.9;
}
