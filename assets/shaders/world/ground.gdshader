shader_type spatial;
render_mode specular_disabled;
// Turf under the grass, in the same colours so that sparse grass looks full.

#include "res://assets/shaders/toon.gdshaderinc"
#include "res://assets/shaders/world/surface.gdshaderinc"

uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D scan : hint_default_black, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float span = 3.2; // metres until the scan repeats
uniform float wear = 1.0; // how much of the scan's own light and dark shows
uniform float broad = 0.05; // smaller makes larger patches
uniform float speckle = 0.18;
uniform vec4 dark : source_color = vec4(0.36, 0.42, 0.20, 1.0);
uniform vec4 bright : source_color = vec4(0.66, 0.62, 0.28, 1.0);

varying vec3 world;

varying vec3 seen_at;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	seen_at = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float patches = texture(noise, world.xz * broad).r;
	float detail = texture(noise, world.xz * 0.4).a;
	ALBEDO = mix(dark.rgb, bright.rgb, smoothstep(0.3, 0.7, mix(patches, detail, speckle))) * 0.9;
	if (surface_detail > 0.0) {
		Relief relief = relief_on_ground(texture(scan, world.xz / span));
		ALBEDO = weathered(ALBEDO, relief, surface_detail * wear);
		NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(relief.lean, 0.0)).xyz * surface_detail * mix(0.4, 1.0, wear));
	}
	SPECULAR = 0.0;
}

void light() {
	vec3 way = LIGHT_IS_DIRECTIONAL ? sunward(LIGHT, seen_at, VIEW_MATRIX) : LIGHT;
	float facing = dot(NORMAL, way) * 0.5 + 0.5;
	DIFFUSE_LIGHT += LIGHT_IS_DIRECTIONAL ? toon(facing, ATTENUATION, 0.5, 0.2, LIGHT_COLOR) * modelled(facing, surface_detail) : lamp(facing, ATTENUATION, LIGHT_COLOR);
}
