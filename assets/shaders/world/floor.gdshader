shader_type spatial;
render_mode specular_disabled;
// The council court: the ideology wheel laid in worn stone. The ruler's sector lights up,
// and its colour runs out along the inlays.

#include "res://assets/shaders/toon.gdshaderinc"
#include "res://assets/shaders/world/surface.gdshaderinc"

global uniform vec4 regime_color : source_color;
global uniform float regime_strength;
global uniform float surface_wetness;

uniform vec4 stone : source_color = vec4(0.55, 0.505, 0.45, 1.0);
uniform vec4 joint : source_color = vec4(0.36, 0.31, 0.36, 1.0);
uniform vec4 moss : source_color = vec4(0.47, 0.47, 0.28, 1.0);
uniform vec4 inlay : source_color = vec4(0.74, 0.55, 0.30, 1.0);
uniform vec3 sectors[6]; // linear
uniform int ruler = -1;
uniform float apothem = 17.0;
uniform sampler2D scan : hint_default_black, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float span = 2.6; // metres until the scan repeats
uniform sampler2D noise : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D broad_noise : repeat_enable, filter_linear_mipmap; // the same picture, for patterns too large to need sharpening

const float COURSE = 0.86;
const float RUN = 1.28;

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
	vec4 broad = texture(broad_noise, p * 0.045);
	vec4 fine = texture(noise, p * 0.21);
	float turn = fract(atan(p.x, -p.y) / TAU + 1.0 + 1.0 / 12.0); // Crown is -Z, clockwise
	int sector = int(floor(turn * 6.0)) % 6;
	float local = (fract(turn * 6.0) - 0.5) * TAU / 6.0;
	float ring_distance = length(p) * cos(local); // straight lines parallel to the walls
	float across = length(p) * sin(local);

	// Paving in courses, with worn, uneven edges.
	float wobble = (fine.r - 0.5) * 0.07;
	float course = ring_distance / COURSE + wobble;
	float row = floor(course);
	float stagger = mod(row, 2.0) * 0.5;
	float run = across / RUN + stagger + wobble;
	vec2 tile = vec2(row, floor(run) + float(sector) * 37.0);
	vec2 to_edge = vec2((0.5 - abs(fract(course) - 0.5)) * COURSE, (0.5 - abs(fract(run) - 0.5)) * RUN);
	float edge_distance = min(to_edge.x, to_edge.y);
	float smoothing = fwidth(edge_distance) + 0.001;
	float joints = 1.0 - smoothstep(0.018, 0.03 + smoothing, edge_distance);
	float bevel = 1.0 - smoothstep(0.02, 0.09, edge_distance);

	float tone = hash(tile);
	vec3 base = stone.rgb * (0.88 + 0.2 * tone) * (0.86 + 0.28 * broad.r);
	base = mix(base, base * vec3(0.93, 0.95, 1.08), hash(tile + 9.0) * 0.6);
	base *= 0.95 + 0.1 * fine.b;
	base = mix(base, base * (0.7 + sectors[sector] * 0.9), 0.07);
	base *= 1.0 + bevel * 0.10 - smoothstep(0.62, 0.8, fine.a) * 0.08;
	float cracks = (1.0 - smoothstep(0.0, 0.16, texture(broad_noise, p * 0.06 + tone * 3.0).g)) * step(0.72, tone);
	base = mix(base, joint.rgb, cracks * 0.45);

	// Every slab shows another piece of the scan, and its edges are rounded off.
	Relief relief = Relief(vec3(0.0), 0.5, 0.5);
	if (surface_detail > 0.0) {
		vec2 at = p / span;
		relief = relief_on_ground(textureGrad(scan, at + vec2(hash(tile + 3.0), hash(tile + 5.0)), dFdx(at), dFdy(at)));
		base = weathered(base, relief, surface_detail);
	}

	float is_ruler = (sector == ruler) ? 1.0 : 0.0;
	base = mix(base, base * (0.35 + regime_color.rgb * 1.3), regime_strength * (0.16 + is_ruler * 0.55));

	float overgrown = smoothstep(0.2, 0.95, ring_distance / apothem) * smoothstep(0.40, 0.58, broad.a * 0.5 + broad.r * 0.5);
	vec3 surface = mix(base, joint.rgb, joints * 0.5);
	surface = mix(surface, moss.rgb * (0.75 + 0.5 * fine.a), clamp(overgrown * (joints * 0.7 + bevel * 0.4 + 0.22), 0.0, 1.0));

	float rim = apothem * 0.42;
	float inlays = max(line(ring_distance - rim, 0.075), line(ring_distance - rim - 0.36, 0.025));
	inlays = max(inlays, max(line(ring_distance - 2.4, 0.055), line(ring_distance - 2.15, 0.02)));
	inlays = max(inlays, line(ring_distance - apothem * 0.86, 0.04));
	float spoke = length(p) * sin(TAU / 12.0 - abs(local));
	inlays = max(inlays, line(spoke, ring_distance < rim ? 0.045 : 0.03) * step(2.4, ring_distance));
	inlays *= 0.55 + 0.45 * smoothstep(0.32, 0.5, fine.a);
	vec3 metal = mix(inlay.rgb * (0.85 + 0.35 * fine.b), regime_color.rgb * 0.7, regime_strength * 0.85);
	surface = mix(surface, metal, inlays);

	// Rain left in the hollows, where something can be reflected.
	float hollow = texture(broad_noise, p * 0.028 + 0.37).r * 0.7 + fine.r * 0.3 - joints * 0.03;
	float puddle = smoothstep(0.635, 0.66, hollow) * surface_wetness;
	float damp = smoothstep(0.59, 0.65, hollow) * surface_wetness;
	surface *= 1.0 - damp * 0.16 - puddle * 0.32;

	float polish = inlays * surface_detail * 0.25;
	vec2 ripple = (texture(broad_noise, p * 0.9 + TIME * 0.03).rg - 0.5) * 0.02 * puddle;
	vec3 lean = relief.lean * surface_detail * (1.0 - joints) * (1.0 - inlays * 0.8) * (1.0 - puddle);
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(lean + vec3(ripple.x, 0.0, ripple.y), 0.0)).xyz);

	// Low sun glances off the gold as you move.
	float glance = pow(clamp(1.0 - dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = surface;
	METALLIC = polish * (1.0 - puddle);
	ROUGHNESS = mix(mix(0.9, 0.35, polish), 0.04, puddle);
	SPECULAR = puddle * 0.75;
	EMISSION = regime_color.rgb * regime_strength * (inlays * 0.5 + is_ruler * 0.04) + metal * inlays * glance * 0.35;
}

void light() {
	float facing = dot(NORMAL, LIGHT) * 0.5 + 0.5;
	DIFFUSE_LIGHT += LIGHT_IS_DIRECTIONAL ? toon(facing, ATTENUATION, 0.5, 0.2, LIGHT_COLOR) * modelled(facing, surface_detail) : lamp(facing, ATTENUATION, LIGHT_COLOR);
	SPECULAR_LIGHT += gleam(NORMAL, LIGHT, VIEW, 0.75) * METALLIC * 1.6 * ATTENUATION * LIGHT_COLOR / PI;
}
