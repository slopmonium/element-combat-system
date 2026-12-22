shader_type spatial;
render_mode specular_disabled;
// Turf under the grass, in the same colours so that sparse grass looks full.

#include "res://assets/shaders/toon.gdshaderinc"

uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec4 dark : source_color = vec4(0.36, 0.42, 0.20, 1.0);
uniform vec4 bright : source_color = vec4(0.66, 0.62, 0.28, 1.0);

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float patches = texture(noise, world.xz * 0.05).r;
	float detail = texture(noise, world.xz * 0.4).a;
	ALBEDO = mix(dark.rgb, bright.rgb, smoothstep(0.3, 0.7, patches * 0.7 + detail * 0.3)) * 0.9;
	SPECULAR = 0.0;
}

void light() {
	DIFFUSE_LIGHT += LIGHT_IS_DIRECTIONAL ? toon(dot(NORMAL, LIGHT) * 0.5 + 0.5, ATTENUATION, 0.5, 0.2, LIGHT_COLOR) : lamp(dot(NORMAL, LIGHT) * 0.5 + 0.5, ATTENUATION, LIGHT_COLOR);
}
