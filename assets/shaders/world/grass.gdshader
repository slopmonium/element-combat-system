shader_type spatial;
render_mode cull_disabled, specular_disabled;
// Tufts swaying in gusts that roll across the island. COLOR.r is the height along a blade.
// INSTANCE_CUSTOM.r is a random number and .g makes it a flower.

#include "res://assets/shaders/toon.gdshaderinc"

uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec4 root : source_color = vec4(0.33, 0.40, 0.19, 1.0);
uniform vec4 tip : source_color = vec4(0.83, 0.74, 0.36, 1.0);
uniform vec4 petal : source_color = vec4(1.0, 0.95, 0.86, 1.0);

varying float along;
varying float patches;
varying vec2 kind;

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	along = COLOR.r;
	kind = INSTANCE_CUSTOM.rg;
	patches = textureLod(noise, origin.xz * 0.05, 0.0).r;
	float gust = textureLod(noise, origin.xz * 0.022 + vec2(TIME * 0.045, TIME * 0.02), 0.0).r;
	float bend = (gust * 1.1 - 0.35 + sin(TIME * 2.6 + kind.x * 6.28) * 0.07) * along * along;
	vec3 push = (inverse(MODEL_MATRIX) * vec4(bend * 0.5, -abs(bend) * 0.14, bend * 0.28, 0.0)).xyz;
	VERTEX += push;
	NORMAL = normalize((inverse(MODEL_MATRIX) * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}

void fragment() {
	vec3 blade = mix(root.rgb, tip.rgb, along * (0.45 + 0.75 * patches)) * (0.9 + 0.2 * kind.x);
	ALBEDO = mix(blade, petal.rgb, kind.y * step(0.8, along));
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	SPECULAR = 0.0;
}

void light() {
	DIFFUSE_LIGHT += LIGHT_IS_DIRECTIONAL ? toon(0.8, ATTENUATION, 0.5, 0.2, LIGHT_COLOR) : lamp(0.8, ATTENUATION, LIGHT_COLOR);
}
